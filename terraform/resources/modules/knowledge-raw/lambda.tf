#
# Lambda (knowledge raw)
#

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

# Lambdaから得たデータはS3の特定のバケットのディレクトリへ保存する
resource "aws_iam_role_policy" "knowledge_raw_worker_role_policy" {
  name = "${aws_lambda_function.data_organize_function.function_name}-role-policy"
  role = aws_iam_role.knowledge_raw_worker_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = {
      Effect   = "Allow"
      Action   = "s3:SetObject"
      Resource = "${var.bucket_arn}/raw"
    }
  })
}

resource "aws_lambda_function" "data_organize_function" {
  function_name = "${var.project_code}-knowledge-raw"
  role          = aws_iam_role.knowledge_raw_worker_role.arn
  runtime       = "nodejs26.x"
  handler       = "main"
  filename      = "function.zip" # todo
  timeout       = 30
}
