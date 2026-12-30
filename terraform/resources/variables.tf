#
# Variables (resources)
#

variable "project_code" {
  description = "project code (from main.tf)"
}

variable "slack_user_oauth_token" {
  description = "slack user oauth token"
  type        = string
  default     = "xoxp-*"
}

variable "slack_bot_oauth_token" {
  description = "slack bot oauth token"
  type        = string
  default     = "xoxb-*"
}

variable "slack_signing_secret" {
  description = "slack signing secret value"
  type        = string
  default     = "xxxxx"
}

variable "slack_socket_token" {
  description = "slack socket token"
  type        = string
  default     = "xapp-*"
}
