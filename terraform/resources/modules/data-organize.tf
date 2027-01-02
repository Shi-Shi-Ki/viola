#
# data organize functions setting
#

locals {
  pipeline = {
    preprocess = {
      source_prefix = "raw/",
      source_path   = "src/lambdas/preprocess",
      dest_prefix   = "processed/",
      timeout       = 300
    }
    structure = {
      source_prefix = "processed/",
      source_path   = "src/lambdas/structure",
      dest_prefix   = "curated/",
      timeout       = 120
    }
    index = {
      source_prefix = "curated/",
      source_path   = "src/lambdas/index",
      dest_prefix   = null,
      timeout       = 120
    }
  }
}

module "data_organizes" {
  source   = "./data-organizes"
  for_each = local.pipeline

  environment                    = var.environment
  project_code                   = var.project_code
  project_root_path              = var.project_root_path
  function_name                  = each.key
  function_timeout               = each.value.timeout
  source_prefix                  = each.value.source_prefix
  source_path                    = each.value.source_path
  dest_prefix                    = each.value.dest_prefix
  private_subnet_id              = var.private_subnet_id
  lambda_security_group_id       = var.lambda_security_group_id
  bucket_arn                     = var.bucket_arn
  dlq_alarm_notice_sns_topic_arn = var.dlq_alarm_notice_sns_topic_arn
}
