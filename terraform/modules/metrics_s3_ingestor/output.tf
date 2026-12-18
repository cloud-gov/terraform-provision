output "metric_lambda_function_name" {
  value = {
    for env in var.environments : env => aws_lambda_function.transform[env].function_name
  }
}

output "bucket_name" {
  value = {
    for env in var.environments : env => aws_s3_bucket.opensearch_metric_buckets[env].bucket
  }
}

output "bucket_arn" {
  value = {
    for env in var.environments : env => aws_s3_bucket.opensearch_metric_buckets[env].arn
  }
}
