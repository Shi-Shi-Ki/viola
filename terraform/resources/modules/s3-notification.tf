#
# S3 -> SQS notification
#

# バケットの通知設定は 1 つのバケットにつき 1 つしか持てない（複数書くと上書きし合う）。
# そのため data-organizes（3 回作られる）の中ではなく、ここに 1 つだけ置き、プレフィックスごとにキューを振り分ける
resource "aws_s3_bucket_notification" "data_organize" {
  bucket = var.bucket_id

  dynamic "queue" {
    for_each = module.data_organizes
    content {
      queue_arn     = queue.value.queue_arn
      events        = ["s3:ObjectCreated:*"]
      filter_prefix = local.pipeline[queue.key].source_prefix
    }
  }

  # キューポリシー（S3 からの送信許可）が先にないと、作成時の検証で失敗する
  depends_on = [module.data_organizes]
}
