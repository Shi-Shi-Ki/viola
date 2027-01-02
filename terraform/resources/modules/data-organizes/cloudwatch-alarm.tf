#
# CloudWatch Alarm
#

resource "aws_cloudwatch_metric_alarm" "data_organize_dlq_alarm" {
  alarm_name          = "${aws_sqs_queue.dlq.name}-alarm"
  alarm_description   = "DLQ (${aws_sqs_queue.dlq.name}) has visible messages"
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 1

  dimensions = {
    QueueName = aws_sqs_queue.dlq.name
  }

  alarm_actions             = [var.dlq_alarm_notice_sns_topic_arn]
  ok_actions                = [var.dlq_alarm_notice_sns_topic_arn]
  insufficient_data_actions = []

  # メッセージが消えてもすぐOKに戻らないようにしたい場合は treat_missing_data を調整
  treat_missing_data = "notBreaching"
}
