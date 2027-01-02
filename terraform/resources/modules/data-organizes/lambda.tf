#
# Lambda (data organize)
#

# Lambdaのrole設定
locals {
  # どの関数にも必要な文
  base_statements = [
    {
      Effect   = "Allow"
      Action   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
      Resource = aws_sqs_queue.this.arn
    },
    {
      Effect   = "Allow"
      Action   = "s3:GetObject"
      Resource = "${var.bucket_arn}/${var.source_prefix}*"
    },
  ]
  # dest_prefix があるときだけ1件、null なら空のリスト
  write_statements = var.dest_prefix == null ? [] : [
    {
      Effect   = "Allow"
      Action   = "s3:PutObject"
      Resource = "${var.bucket_arn}/${var.dest_prefix}*"
    },
  ]
}

resource "aws_iam_role" "data_organize_worker_role" {
  name = "${var.project_code}-${var.function_name}-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "this" {
  name = "${var.project_code}-${var.function_name}"
  role = aws_iam_role.data_organize_worker_role.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = concat(local.base_statements, local.write_statements)
  })
}

# VPC 内で動かすための権限（ネットワークインターフェースの作成など。ログの権限も含む）
resource "aws_iam_role_policy_attachment" "vpc_access_exec" {
  role       = aws_iam_role.data_organize_worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

resource "aws_lambda_function" "data_organize_function" {
  function_name    = "${var.project_code}-${var.function_name}"
  role             = aws_iam_role.data_organize_worker_role.arn
  runtime          = "nodejs26.x"
  handler          = "index.handler" # esbuild の出力 index.mjs の handler 関数
  filename         = data.archive_file.function_zip.output_path
  source_code_hash = data.archive_file.function_zip.output_base64sha256 # 中身が変わったら更新
  timeout          = var.function_timeout
  layers           = [aws_lambda_layer_version.layer_version.arn] # 依存パッケージ（下で作るレイヤー）
  vpc_config {                                                    # idはvpc.tfで定義
    subnet_ids         = [var.private_subnet_id]
    security_group_ids = [var.lambda_security_group_id]
  }
}

# SQS -> Lambdaの紐付け
resource "aws_lambda_event_source_mapping" "sqs_trigger" {
  event_source_arn = aws_sqs_queue.this.arn
  function_name    = aws_lambda_function.data_organize_function.arn
  batch_size       = 10
  enabled          = true

  function_response_types = ["ReportBatchItemFailures"]
}

locals {
  source_dir   = "${var.project_root_path}/${var.source_path}"
  build_dir    = "${path.module}/.build/${var.function_name}"
  layer_src    = "${local.build_dir}/layer"
  package_name = "@viola/lambda-${var.function_name}"
}

resource "terraform_data" "prepare_layer" {
  triggers_replace = {
    package_json = filesha256("${var.project_root_path}/${var.source_path}/package.json")
    lockfile     = filesha256("${var.project_root_path}/pnpm-lock.yaml")
  }

  provisioner "local-exec" {
    working_dir = var.project_root_path
    command     = <<-EOT
      rm -rf "${abspath(local.layer_src)}"
      # --prod: 本番用の依存だけ。node-linker=hoisted: シンボリックリンクを使わない平らな node_modules にする
      pnpm --filter ${local.package_name} deploy --prod --config.node-linker=hoisted "${abspath(local.layer_src)}/nodejs"
    EOT
  }
}

data "archive_file" "layer_zip" {
  type        = "zip"
  source_dir  = local.layer_src
  output_path = "${local.build_dir}/layer.zip"
  depends_on  = [terraform_data.prepare_layer]
}

resource "aws_lambda_layer_version" "layer_version" {
  layer_name          = "${var.project_code}-${var.function_name}-deps"
  filename            = data.archive_file.layer_zip.output_path
  source_code_hash    = data.archive_file.layer_zip.output_base64sha256
  compatible_runtimes = ["nodejs26.x"]
}

# 関数本体: ソース（src/ 以下と package.json）が変わったら esbuild でビルドし直して zip にする
resource "terraform_data" "build_function" {
  triggers_replace = {
    source = sha256(join("", [for f in sort(fileset("${local.source_dir}/src", "**")) : filesha256("${local.source_dir}/src/${f}")]))
    pkg    = filesha256("${local.source_dir}/package.json")
  }

  provisioner "local-exec" {
    working_dir = var.project_root_path
    command     = "pnpm --filter ${local.package_name} build"
  }
}

data "archive_file" "function_zip" {
  type        = "zip"
  source_dir  = "${local.source_dir}/dist"
  output_path = "${local.build_dir}/function.zip"
  depends_on  = [terraform_data.build_function]
}
