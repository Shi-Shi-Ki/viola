#
# Variables (resources/module)
#

variable "project_code" {
  description = "project code (from main.tf)"
}

variable "private_subnet_id" {
  description = "private subnet id (from main.tf)"
}

variable "bucket_arn" {
  description = "s3 bucket arn (from main.tf)"
}

variable "lambda_security_group_id" {
  description = "lambda security group id (from main.tf)"
}

variable "dlq_alarm_notice_sns_topic_arn" {
  description = "dlq alarm notice sns topic arn (from main.tf)"
}
