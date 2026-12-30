#
# (main) variables
#

variable "project_code" {
  description = "project code"
  type        = string
  default     = "viola"
}

variable "aws_region" {
  description = "region"
  type        = string
  default     = "ap-northeast-1"
}

variable "aws_profile" {
  description = "Terraform実行に使うAWS CLIプロファイル名（~/.aws/configのprofile名）"
  type        = string
  default     = "localstack"
}
