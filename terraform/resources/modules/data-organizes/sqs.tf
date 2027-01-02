#
# SQS (data organize)
#

# Dead Letter Queue
resource "aws_sqs_queue" "dlq" {
  name = "${var.project_code}-${var.function_name}-dlq"
  # 調べる前に消えないよう、保持期間を上限の 14 日にする（標準は 4 日）
  message_retention_seconds = 1209600
}

# Queue
resource "aws_sqs_queue" "this" {
  name = "${var.project_code}-${var.function_name}-queue"

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = 3
  })
  # 可視性タイムアウト（AWSの推奨はLambdaの関数タイムアウトの6倍）
  visibility_timeout_seconds = var.function_timeout * 6
}

# S3 からこのキューへの送信を許可する（自分のバケットからだけ）
resource "aws_sqs_queue_policy" "this" {
  queue_url = aws_sqs_queue.this.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.this.arn
      Condition = {
        ArnEquals = { "aws:SourceArn" = var.bucket_arn }
      }
    }]
  })
}
