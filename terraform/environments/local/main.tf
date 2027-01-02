#
# (main/environments) local
#

terraform {
  required_version = ">= 1.17"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = {
      Environment = "local"
      ManagedBy   = "terraform"
      Project     = module.commons.output_project_code
    }
  }
}

module "commons" {
  source = "../commons"
}

module "resources" {
  source = "../../resources"

  environment  = "local"
  project_code = module.commons.output_project_code
}

module "modules" {
  source = "../../resources/modules"

  environment                    = "local"
  project_code                   = module.commons.output_project_code
  project_root_path              = module.commons.output_project_root_path
  private_subnet_id              = module.resources.output_private_subnet_id
  bucket_id                      = module.resources.output_s3_id
  bucket_arn                     = module.resources.output_s3_arn
  lambda_security_group_id       = module.resources.output_lambda_security_group_id
  dlq_alarm_notice_sns_topic_arn = module.resources.output_dlq_alarm_notice_sns_topic_arn
}
