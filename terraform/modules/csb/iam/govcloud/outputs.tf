// CSB
output "openbao_environment" {
  description = "Non-secret deployment defaults consumed by the existing CSB deployment."
  value = {
    BP_OPENBAO_PARAMETER_KEY_ID  = aws_kms_key.openbao_custody.arn
    BP_OPENBAO_ROOT_STORE_PREFIX = local.openbao_root_store_prefix
    BP_OPENBAO_RECOVERY_PREFIX   = local.openbao_recovery_prefix
  }
}

// SES brokerpak
output "ses_access_key_id_curr" {
  value = aws_iam_access_key.brokerpak_aws_ses.id
}

output "ses_secret_access_key_curr" {
  value     = aws_iam_access_key.brokerpak_aws_ses.secret
  sensitive = true
}

output "csb_access_key_id_prev" {
  value = ""
}

output "csb_secret_access_key_prev" {
  value     = ""
  sensitive = true
}

output "csb_access_key_id_curr" {
  value = aws_iam_access_key.brokerpak_aws_ses.id
}

output "csb_secret_access_key_curr" {
  value     = aws_iam_access_key.brokerpak_aws_ses.secret
  sensitive = true
}

// OpenBao brokerpak
output "openbao_access_key_id_curr" {
  value = aws_iam_access_key.brokerpak_openbao.id
}

output "openbao_secret_access_key_curr" {
  value     = aws_iam_access_key.brokerpak_openbao.secret
  sensitive = true
}

// CSB Helper
output "csb_helper_access_key_id_prev" {
  value = ""
}

output "csb_helper_secret_access_key_prev" {
  value     = ""
  sensitive = true
}

output "csb_helper_access_key_id_curr" {
  value = aws_iam_access_key.csb_helper.id
}

output "csb_helper_secret_access_key_curr" {
  value     = aws_iam_access_key.csb_helper.secret
  sensitive = true
}

// Concourse
output "concourse_access_key_id_prev" {
  value = ""
}

output "concourse_secret_access_key_prev" {
  value     = ""
  sensitive = true
}

output "concourse_access_key_id_curr" {
  value = aws_iam_access_key.concourse.id
}

output "concourse_secret_access_key_curr" {
  value     = aws_iam_access_key.concourse.secret
  sensitive = true
}

// ECR
output "ecr_access_key_id_curr" {
  value = module.ecr_user.access_key_id_curr
}

output "ecr_secret_access_key_curr" {
  value     = module.ecr_user.secret_access_key_curr
  sensitive = true
}

output "ecr_access_key_id_prev" {
  value = module.ecr_user.access_key_id_prev
}

output "ecr_secret_access_key_prev" {
  value     = module.ecr_user.secret_access_key_prev
  sensitive = true
}
