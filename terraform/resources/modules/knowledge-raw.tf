#
# knowledge row data import setting
#

module "knowledge" {
  source = "./knowledge-raw"

  project_code = var.project_code
  bucket_arn   = var.bucket_arn
}
