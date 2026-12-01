data "aws_iam_policy_document" "elasticache_broker_policy" {
  statement {
    actions = [
      "elasticache:DescribeReplicationGroups",
      "elasticache:CreateReplicationGroup",
      "elasticache:DeleteReplicationGroup",
      "elasticache:CreateCacheParameterGroup",
      "elasticache:ModifyCacheParameterGroup",
      "elasticache:DeleteCacheParameterGroup"
    ]

    resources = [
      "*"
    ]
  }
}

resource "aws_iam_policy" "iam_policy" {
  name   = var.policy_name
  policy = data.aws_iam_policy_document.elasticache_broker_policy.json
}


data "aws_iam_policy_document" "platform_elasticache_policy" {
  statement {
    actions = [
      "elasticache:DescribeReplicationGroups",
      "elasticache:DescribeCacheClusters",
      "elasticache:DescribeEvents",
      "elasticache:DescribeUpdateActions",
      "elasticache:BatchApplyUpdateAction",
    ]

    resources = [
      "arn:${var.aws_partition}:elasticache:${var.aws_default_region}:${var.account_id}:replicationgroup:db-*",
      "arn:${var.aws_partition}:elasticache:${var.aws_default_region}:${var.account_id}:replicationgroup:${local.elasticache_prefix}-*",
      "arn:${var.aws_partition}:elasticache:${var.aws_default_region}:${var.account_id}:replicationgroup:cg-aws-broker-${local.redis_prefix}-redis-*"
    ]
  }
}

resource "aws_iam_policy" "platform_iam_policy" {
  name   = var.platform_policy_name
  policy = data.aws_iam_policy_document.platform_elasticache_policy.json
}

locals {
  elasticache_prefix_map = {
    "production" : "prd",
    "staging" : "stg",
    "development" : "dev"
  }
  elasticache_prefix = local.elasticache_prefix_map[var.stack_description]
}

locals {
  redis_prefix_map = {
    "production" : "prod",
    "staging" : "stage",
    "development" : "development"
  }
  redis_prefix = local.redis_prefix_map[var.stack_description]
}
