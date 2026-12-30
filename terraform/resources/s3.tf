#
# S3
#

resource "aws_s3_bucket" "viola_llm_knowledge" {
  bucket        = "${var.project_code}-llm-knowledge"
  force_destroy = true
}

# パブリックアクセスを全面ブロック
resource "aws_s3_bucket_public_access_block" "viola_llm_knowledge" {
  bucket = aws_s3_bucket.viola_llm_knowledge.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# バージョニング有効化
resource "aws_s3_bucket_versioning" "viola_llm_knowledge" {
  bucket = aws_s3_bucket.viola_llm_knowledge.id

  versioning_configuration {
    status = "Enabled"
  }
}

# サーバー側暗号化（SSE-S3）
resource "aws_s3_bucket_server_side_encryption_configuration" "viola_llm_knowledge" {
  bucket = aws_s3_bucket.viola_llm_knowledge.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

### Output

output "output_s3_id" {
  value       = aws_s3_bucket.viola_llm_knowledge.id
  type        = string
  description = "s3 id"
}

output "output_s3_arn" {
  value       = aws_s3_bucket.viola_llm_knowledge.arn
  type        = string
  description = "s3 arn"
}
