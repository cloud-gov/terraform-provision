data "aws_iam_policy_document" "logs_opensearch_s3_policy" {
  statement {
    actions = [
      "s3:PutObject",
      "s3:GetObject"
    ]

    resources = [
      "arn:${var.aws_partition}:s3:::logs-opensearch-*/*"
    ]
  }
  statement {
    actions = [
      "s3:ListBucket"
    ]

    resources = [
      "arn:${var.aws_partition}:s3:::logs-opensearch-*"
    ]
  }

  # SQS permissions for logstash-input-s3-sns-sqs, scoped to the specific
  # notification queues provisioned for this ingestor (AC-6 least
  # privilege), not a wildcard resource. See
  # docs/decisions/0002-adopt-sqs-notification-driven-s3-ingestion.md.
  dynamic "statement" {
    for_each = length(var.sqs_queue_arns) > 0 ? [1] : []

    content {
      actions = [
        "sqs:ReceiveMessage",
        "sqs:DeleteMessage",
        "sqs:ChangeMessageVisibility",
        "sqs:GetQueueAttributes",
        "sqs:GetQueueUrl"
      ]

      resources = var.sqs_queue_arns
    }
  }
}

resource "aws_iam_policy" "iam_policy" {
  name   = var.policy_name
  policy = data.aws_iam_policy_document.logs_opensearch_s3_policy.json
}
