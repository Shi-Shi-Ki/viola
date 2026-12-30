#
# EventBridge
#

resource "aws_iam_role" "knowledge_raw_scheduler_role" {
  name = "${var.project_code}-knowledge-raw-scheduler-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "scheduler.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "knowledge_raw_scheduler_policy" {
  role = aws_iam_role.knowledge_raw_scheduler_role.name
  policy = jsonencode(
    {
      Version = "2012-10-17",
      Statement = [
        {
          Action = [
            "lambda:InvokeFunction",
          ],
          Effect   = "Allow",
          Resource = aws_lambda_function.data_organize_function.arn,
        },
      ],
    }
  )
}

resource "aws_iam_role_policy_attachment" "knowledge_raw_scheduler_policy_attachment" {
  role       = aws_iam_role.knowledge_raw_scheduler_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_scheduler_schedule_group" "knowledge_raw_scheduler_group" {
  name = "${var.project_code}-knowledge-row-collect-group"
}

resource "aws_scheduler_schedule" "knowledge_raw_scheduler" {
  name       = "${var.project_code}-knowledge-row-collect-scheduler"
  group_name = aws_scheduler_schedule_group.knowledge_raw_scheduler_group.name

  flexible_time_window {
    mode = "OFF"
  }

  schedule_expression_timezone = "Asia/Tokyo"
  schedule_expression          = "cron(* 1 * * ? *)" # （localstackでは動かないけど）例えば1時間おきにスレッド情報を取得
  state                        = "ENABLED"

  target {
    arn      = aws_lambda_function.data_organize_function.arn
    role_arn = aws_iam_role.knowledge_raw_scheduler_role.arn

    retry_policy {
      maximum_event_age_in_seconds = 60
      maximum_retry_attempts       = 2
    }
  }
}
