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
  function_name = "${var.project_code}-${var.function_name}"
  role          = aws_iam_role.data_organize_worker_role.arn
  runtime       = "nodejs26.x"
  handler       = "index.handler"               # esbuild の出力 index.mjs の handler 関数
  filename      = "${path.module}/function.zip" # todo: ビルドした zip に置き換える
  timeout       = var.function_timeout
  vpc_config { # idはvpc.tfで定義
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
