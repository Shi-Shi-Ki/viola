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
  function_name = "${var.project_code}-knowledge-raw"
  role          = aws_iam_role.knowledge_raw_worker_role.arn
  runtime       = "nodejs26.x"
  handler       = "index.handler"               # esbuild の出力 index.mjs の handler 関数
  filename      = "${path.module}/function.zip" # todo: ビルドした zip に置き換える
  timeout       = 30
}
