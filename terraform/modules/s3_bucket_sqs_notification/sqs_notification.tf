resource "aws_sqs_queue" "s3_events" {
  name                       = "${var.name}-s3-events"
  visibility_timeout_seconds = var.visibility_timeout_seconds
  message_retention_seconds  = var.message_retention_seconds
  receive_wait_time_seconds  = var.receive_wait_time_seconds

  # SQS-managed server-side encryption (SSE-SQS). Satisfies SC-28 (protection
  # of information at rest) without requiring a dedicated KMS key for what
  # is transient object-created metadata, not the log content itself.
  sqs_managed_sse_enabled = true

  tags = var.tags
}


data "aws_iam_policy_document" "s3_events_queue_policy" {
  statement {
    sid    = "AllowS3BucketToSendMessages"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.s3_events.arn]

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [var.bucket_arn]
    }
  }
}

resource "aws_sqs_queue_policy" "s3_events" {
  queue_url = aws_sqs_queue.s3_events.id
  policy    = data.aws_iam_policy_document.s3_events_queue_policy.json
}

resource "aws_s3_bucket_notification" "s3_events" {
  bucket = var.bucket_id

  queue {
    queue_arn     = aws_sqs_queue.s3_events.arn
    events        = ["s3:ObjectCreated:*"]
    filter_prefix = var.filter_prefix
  }

  depends_on = [aws_sqs_queue_policy.s3_events]
}
