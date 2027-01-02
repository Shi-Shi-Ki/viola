#
# Lambda (knowledge raw)
#

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

resource "aws_iam_role" "knowledge_raw_worker_role" {
  name = "${var.project_code}-knowledge-raw-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# Slack から取得したデータを S3 の raw/ に保存する。Slack のトークンは SSM から読む
resource "aws_iam_role_policy" "knowledge_raw_worker_role_policy" {
  name = "${var.project_code}-knowledge-raw-policy"
  role = aws_iam_role.knowledge_raw_worker_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:PutObject"
        Resource = "${var.bucket_arn}/raw/*"
      },
      {
        Effect   = "Allow"
        Action   = "ssm:GetParameter"
        Resource = "arn:aws:ssm:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:parameter/${var.project_code}/slack_bot_oauth_token"
      },
    ]
  })
}

# ログ出力の権限（VPC の外で動くので Basic で足りる）
resource "aws_iam_role_policy_attachment" "knowledge_raw_basic_exec" {
  role       = aws_iam_role.knowledge_raw_worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "fetch_threads" {
  function_name    = "${var.project_code}-knowledge-raw"
  role             = aws_iam_role.knowledge_raw_worker_role.arn
  runtime          = "nodejs26.x"
  handler          = "index.handler" # esbuild の出力 index.mjs の handler 関数
  filename         = data.archive_file.function_zip.output_path
  source_code_hash = data.archive_file.function_zip.output_base64sha256 # 中身が変わったら更新
  timeout          = 30
}

# 関数本体: ソース（src/ 以下と package.json）が変わったら esbuild でビルドし直して zip にする
locals {
  source_dir = "${var.project_root_path}/src/lambdas/fetch-threads"
}

resource "terraform_data" "build_function" {
  triggers_replace = {
    source = sha256(join("", [for f in sort(fileset("${local.source_dir}/src", "**")) : filesha256("${local.source_dir}/src/${f}")]))
    pkg    = filesha256("${local.source_dir}/package.json")
  }

  provisioner "local-exec" {
    working_dir = var.project_root_path
    command     = "pnpm --filter @viola/lambda-fetch-threads build"
  }
}

data "archive_file" "function_zip" {
  type        = "zip"
  source_dir  = "${local.source_dir}/dist"
  output_path = "${path.module}/.build/fetch-threads/function.zip"
  depends_on  = [terraform_data.build_function]
}
