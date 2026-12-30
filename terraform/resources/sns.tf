#
# SNS
#

resource "aws_sns_topic" "data_organize_dlq_notification" {
  name = "data_organize_dlq_notification"
}

resource "aws_sns_topic_subscription" "sns_test_subscription" {
  topic_arn = aws_sns_topic.data_organize_dlq_notification.arn
  protocol  = "email"
  endpoint  = "YOUR_EMAIL_GOES_HERE" # todo
}

### Output

output "output_dlq_alarm_notice_sns_topic_arn" {
  description = "output dlq alarm notice sns topic arn"
  type        = string
  value       = aws_sns_topic.data_organize_dlq_notification.arn
}
