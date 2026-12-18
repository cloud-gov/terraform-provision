variable "name" {
  description = "Name prefix used for the SQS queue (queue will be named \"${name}-s3-events\")."
  type        = string
}

variable "bucket_id" {
  description = "ID (name) of the S3 bucket to attach the notification to."
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the S3 bucket to attach the notification to. Used to scope the queue policy (least privilege, AC-6) to this bucket only."
  type        = string
}

variable "aws_partition" {
  description = "AWS partition the bucket/queue live in (e.g. aws, aws-us-gov)."
  type        = string
}

variable "filter_prefix" {
  description = "Optional S3 key prefix filter for the ObjectCreated notification. Empty string means no prefix filter."
  type        = string
  default     = ""
}

variable "visibility_timeout_seconds" {
  description = <<-EOT
    How long a message is invisible to other consumers after being received.
    Must be long enough for logstash-input-s3-sns-sqs to download and process
    the referenced object; the plugin README recommends 5-10 minutes.
  EOT
  type        = number
  default     = 300
}

variable "message_retention_seconds" {
  description = <<-EOT
    How long undelivered/unprocessed messages stay in the queue. The
    logstash-input-s3-sns-sqs README recommends >= 4 days so a weekend of
    faulty log processing can be recovered from.
  EOT
  type        = number
  default     = 345600 # 4 days
}

variable "receive_wait_time_seconds" {
  description = <<-EOT
    SQS long-poll "Receive Message Wait Time". logstash-input-s3-sns-sqs
    uses this to size its own shutdown wait; ~10s is recommended upstream.
  EOT
  type        = number
  default     = 10
}

variable "tags" {
  description = "Tags to apply to the SQS queue."
  type        = map(string)
  default     = {}
}
