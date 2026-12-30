#
# Outputs (resources/modules/data-organizes)
#

output "queue_arn" {
  description = "trigger queue arn (S3 の通知先)"
  type        = string
  value       = aws_sqs_queue.this.arn
}

output "function_arn" {
  description = "lambda function arn"
  type        = string
  value       = aws_lambda_function.data_organize_function.arn
}
