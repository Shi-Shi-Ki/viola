#
# knowledge raw data import setting
#

module "knowledge" {
  source = "./knowledge-raw"

  project_code      = var.project_code
  project_root_path = var.project_root_path
  bucket_arn        = var.bucket_arn
}
