output "queue_arn" {
  value = aws_sqs_queue.s3_events.arn
}

output "queue_url" {
  value = aws_sqs_queue.s3_events.id
}

output "queue_name" {
  value = aws_sqs_queue.s3_events.name
}
