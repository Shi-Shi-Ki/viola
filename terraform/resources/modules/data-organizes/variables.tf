#
# Variables (resources/modules/data-organizes)
#

variable "project_code" {
  description = "project code (from data-organize.tf)"
}

variable "function_name" {
  description = "function name (from data-organize.tf)"
}

variable "function_timeout" {
  description = "function timeout (from data-organize.tf)"
}

variable "private_subnet_id" {
  description = "private subnet id (from data-organize.tf)"
}

variable "lambda_security_group_id" {
  description = "lambda security group id (from data-organize.tf)"
}

variable "source_prefix" {
  description = "source prefix (from data-organize.tf)"
}

variable "dest_prefix" {
  description = "dest prefix (from data-organize.tf)"
}

variable "bucket_arn" {
  description = "s3 bucket arn (from data-organize.tf)"
}

variable "dlq_alarm_notice_sns_topic_arn" {
  description = "dlq alarm notice sns topic arn (from data-organize.tf)"
}
