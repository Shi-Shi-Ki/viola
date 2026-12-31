#
# Variables (resources/modules/data-organizes)
#

variable "environment" {
  description = "environment name (from data-organize.tf)"
  type        = string
}

variable "project_code" {
  description = "project code (from data-organize.tf)"
  type        = string
}

variable "project_root_path" {
  description = "project root path (from data-organize.tf)"
  type        = string
}

variable "function_name" {
  description = "function name (from data-organize.tf)"
  type        = string
}

variable "function_timeout" {
  description = "function timeout seconds (from data-organize.tf)"
  type        = number
}

variable "private_subnet_id" {
  description = "private subnet id (from data-organize.tf)"
  type        = string
}

variable "lambda_security_group_id" {
  description = "lambda security group id (from data-organize.tf)"
  type        = string
}

variable "source_prefix" {
  description = "source prefix (from data-organize.tf)"
  type        = string
}

variable "source_path" {
  description = "source path (from data-organize.tf)"
  type        = string
}

variable "dest_prefix" {
  description = "dest prefix (from data-organize.tf). S3 に書かない関数は null"
  type        = string
  default     = null
}

variable "bucket_arn" {
  description = "s3 bucket arn (from data-organize.tf)"
  type        = string
}

variable "dlq_alarm_notice_sns_topic_arn" {
  description = "dlq alarm notice sns topic arn (from data-organize.tf)"
  type        = string
}
