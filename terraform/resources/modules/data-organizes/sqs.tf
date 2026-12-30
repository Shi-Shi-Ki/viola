#
# SQS (data organize)
#

# Dead Letter Queue
resource "aws_sqs_queue" "dlq" {
  name = "${var.project_code}-${var.function_name}-dlq"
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
