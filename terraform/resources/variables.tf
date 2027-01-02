#
# Variables (resources)
#

variable "environment" {
  description = "environment name (from main.tf)"
  type        = string
}

variable "project_code" {
  description = "project code (from main.tf)"
  type        = string
}

# SSM の初期値（value_wo で書き込むだけで state には残らない。本物の値はコンソールなどで上書きする）
variable "slack_user_oauth_token" {
  description = "slack user oauth token"
  type        = string
  default     = "xoxp-*"
  sensitive   = true
}

variable "slack_bot_oauth_token" {
  description = "slack bot oauth token"
  type        = string
  default     = "xoxb-*"
  sensitive   = true
}

variable "slack_socket_token" {
  description = "slack socket token"
  type        = string
  default     = "xapp-*"
  sensitive   = true
}
