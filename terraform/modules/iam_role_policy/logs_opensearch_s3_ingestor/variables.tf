variable "policy_name" {
}

variable "account_id" {
}

variable "aws_partition" {
}

variable "aws_default_region" {
}

variable "sqs_queue_arns" {
  description = <<-EOT
    ARNs of the SQS queues the logstash-input-s3-sns-sqs ingestors
    (ingestor_s3, ingestor_aws_metrics, ingestor_cloudwatch_logs,
    ingestor_falco)
  EOT
  type        = list(string)
  default     = []
}
