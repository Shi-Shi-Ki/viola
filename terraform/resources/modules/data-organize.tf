#
# data organize functions setting
#

locals {
  pipeline = {
    preprocess = { source_prefix = "raw/", dest_prefix = "processed/", timeout = 300 }
    structure  = { source_prefix = "processed/", dest_prefix = "curated/", timeout = 120 }
    index      = { source_prefix = "curated/", dest_prefix = null, timeout = 120 }
  }
}

module "data_organizes" {
  source   = "./data-organizes"
  for_each = local.pipeline

  project_code                   = var.project_code
  function_name                  = each.key
  function_timeout               = each.value.timeout
  source_prefix                  = each.value.source_prefix
  dest_prefix                    = each.value.dest_prefix
  private_subnet_id              = var.private_subnet_id
  lambda_security_group_id       = var.lambda_security_group_id
  bucket_arn                     = var.bucket_arn
  dlq_alarm_notice_sns_topic_arn = var.dlq_alarm_notice_sns_topic_arn
}
