#
# SSM
#

# Slackのユーザートークン
resource "aws_ssm_parameter" "slack_user_oauth_token" {
  name             = "/${var.project_code}/slack_user_oauth_token"
  type             = "SecureString"
  value_wo         = var.slack_user_oauth_token
  value_wo_version = 1
  description      = "slack user oauth token"
}

# Slackのbotトークン
resource "aws_ssm_parameter" "slack_bot_oauth_token" {
  name             = "/${var.project_code}/slack_bot_oauth_token"
  type             = "SecureString"
  value_wo         = var.slack_bot_oauth_token
  value_wo_version = 1
  description      = "slack bot oauth token"
}

# Slackのソケットトークン
resource "aws_ssm_parameter" "slack_socket_token" {
  name             = "/${var.project_code}/slack_socket_token"
  type             = "SecureString"
  value_wo         = var.slack_socket_token
  value_wo_version = 1
  description      = "slack socket token"
}
