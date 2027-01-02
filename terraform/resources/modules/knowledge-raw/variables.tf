#
# Variables (resources/modules/knowledge-raw)
#

variable "project_code" {
  description = "project code (from knowledge-raw.tf)"
  type        = string
}

variable "bucket_arn" {
  description = "s3 bucket arn (from knowledge-raw.tf)"
  type        = string
}

variable "project_root_path" {
  description = "project root path (from knowledge-raw.tf)"
  type        = string
}
