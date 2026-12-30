#
# Variables (resources/modules)
#

variable "project_code" {
  description = "project code (from main.tf)"
  type        = string
}

variable "private_subnet_id" {
  description = "private subnet id (from main.tf)"
  type        = string
}

variable "bucket_id" {
  description = "s3 bucket id (from main.tf)"
  type        = string
}

variable "bucket_arn" {
  description = "s3 bucket arn (from main.tf)"
  type        = string
}

variable "lambda_security_group_id" {
  description = "lambda security group id (from main.tf)"
  type        = string
}

variable "dlq_alarm_notice_sns_topic_arn" {
  description = "dlq alarm notice sns topic arn (from main.tf)"
  type        = string
}
