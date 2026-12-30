#
# SNS
#

# DLQ アラームの通知先
resource "aws_sns_topic" "data_organize_dlq_notification" {
  name = "${var.project_code}-data-organize-dlq-alarm"
}

# 通知先（Slack）が決まるまで保留。
# Slack には AWS Chatbot（Amazon Q Developer in chat applications）でつなぐ想定（LocalStack 非対応のため Phase 3）
# resource "aws_chatbot_slack_channel_configuration" "dlq_alarm" {
#   configuration_name = "${var.project_code}-dlq-alarm"
#   iam_role_arn       = "<Chatbot 用の IAM ロール>"
#   slack_team_id      = "<Slack ワークスペース ID>"
#   slack_channel_id   = "<Slack チャンネル ID>"
#   sns_topic_arns     = [aws_sns_topic.data_organize_dlq_notification.arn]
# }

### Output

output "output_dlq_alarm_notice_sns_topic_arn" {
  description = "dlq alarm notice sns topic arn"
  type        = string
  value       = aws_sns_topic.data_organize_dlq_notification.arn
}
