locals {
  openbao_root_store_prefix = "/csb/openbao/${var.stack_description}/root"
  openbao_recovery_prefix   = "/csb/openbao/${var.stack_description}/recovery"
  openbao_guid_pattern      = "????????-????-????-????-????????????"
  openbao_runtime_user_arn  = "arn:${data.aws_partition.current.partition}:iam::${local.this_aws_account_id}:user/cf/openbao/bao-${local.openbao_guid_pattern}"
  openbao_root_parameters   = "arn:${data.aws_partition.current.partition}:ssm:${data.aws_region.current.region}:${local.this_aws_account_id}:parameter${local.openbao_root_store_prefix}/*"
  openbao_recovery_params   = "arn:${data.aws_partition.current.partition}:ssm:${data.aws_region.current.region}:${local.this_aws_account_id}:parameter${local.openbao_recovery_prefix}/*"
  openbao_seal_keys         = "arn:${data.aws_partition.current.partition}:kms:${data.aws_region.current.region}:${local.this_aws_account_id}:key/*"
  openbao_seal_aliases      = "arn:${data.aws_partition.current.partition}:kms:${data.aws_region.current.region}:${local.this_aws_account_id}:alias/csb/openbao/bao-${local.openbao_guid_pattern}-seal"
}

# Shared by this environment
resource "aws_kms_key" "openbao_custody" {
  description             = "${var.stack_description} OpenBao broker credential custody"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  tags = {
    Name = "${var.stack_description}-csb-openbao-custody"
  }

  lifecycle {
    prevent_destroy = true
    precondition {
      condition     = data.aws_partition.current.partition == "aws-us-gov"
      error_message = "OpenBao prerequisites must be provisioned in AWS GovCloud."
    }
  }
}

resource "aws_kms_alias" "openbao_custody" {
  name          = "alias/csb/${var.stack_description}/openbao-custody"
  target_key_id = aws_kms_key.openbao_custody.key_id
}

data "aws_iam_policy_document" "brokerpak_openbao_govcloud" {
  statement {
    sid    = "RuntimeIAMUsers"
    effect = "Allow"
    actions = [
      "iam:CreateUser",
      "iam:GetUser",
      "iam:DeleteUser",
      "iam:UpdateUser",
      "iam:TagUser",
      "iam:UntagUser",
      "iam:ListUserTags",
      "iam:ListGroupsForUser",
      "iam:ListAttachedUserPolicies",
      "iam:PutUserPolicy",
      "iam:GetUserPolicy",
      "iam:DeleteUserPolicy",
      "iam:CreateAccessKey",
      "iam:ListAccessKeys",
      "iam:UpdateAccessKey",
      "iam:DeleteAccessKey",
    ]
    resources = [local.openbao_runtime_user_arn]
  }

  statement {
    sid       = "CreateTaggedSealKeys"
    effect    = "Allow"
    actions   = ["kms:CreateKey", "kms:TagResource"]
    resources = ["*"]

    condition {
      test     = "StringLike"
      variable = "aws:RequestTag/OpenBaoInstance"
      values   = [local.openbao_guid_pattern]
    }
  }

  statement {
    sid    = "ManageTaggedSealKeys"
    effect = "Allow"
    actions = [
      "kms:DescribeKey",
      "kms:GetKeyPolicy",
      "kms:GetKeyRotationStatus",
      "kms:ListResourceTags",
      "kms:EnableKeyRotation",
      "kms:DisableKeyRotation",
      "kms:UpdateKeyDescription",
      "kms:TagResource",
      "kms:UntagResource",
      "kms:ScheduleKeyDeletion",
      "kms:CancelKeyDeletion",
      "kms:CreateAlias",
      "kms:UpdateAlias",
      "kms:DeleteAlias",
    ]
    resources = [local.openbao_seal_keys]

    condition {
      test     = "StringLike"
      variable = "aws:ResourceTag/OpenBaoInstance"
      values   = [local.openbao_guid_pattern]
    }
  }

  statement {
    sid       = "ManageSealAliases"
    effect    = "Allow"
    actions   = ["kms:CreateAlias", "kms:UpdateAlias", "kms:DeleteAlias"]
    resources = [local.openbao_seal_aliases]
  }

  statement {
    sid       = "ListAliases"
    effect    = "Allow"
    actions   = ["kms:ListAliases"]
    resources = ["*"]
  }

  statement {
    sid       = "BrokerRootAndBindingReservations"
    effect    = "Allow"
    actions   = ["ssm:PutParameter", "ssm:GetParameter", "ssm:DeleteParameter"]
    resources = [local.openbao_root_parameters]
  }

  statement {
    sid       = "WriteAndCheckRetainedRecovery"
    effect    = "Allow"
    actions   = ["ssm:PutParameter", "ssm:GetParameter"]
    resources = [local.openbao_recovery_params]
  }

  statement {
    sid       = "EncryptCustodyThroughSSM"
    effect    = "Allow"
    actions   = ["kms:Encrypt", "kms:GenerateDataKey"]
    resources = [aws_kms_key.openbao_custody.arn]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["ssm.${data.aws_region.current.region}.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "kms:EncryptionContext:PARAMETER_ARN"
      values   = [local.openbao_root_parameters, local.openbao_recovery_params]
    }
  }

  statement {
    sid       = "DecryptBrokerRootOnly"
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = [aws_kms_key.openbao_custody.arn]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["ssm.${data.aws_region.current.region}.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "kms:EncryptionContext:PARAMETER_ARN"
      values   = [local.openbao_root_parameters]
    }
  }
}

resource "aws_iam_policy" "brokerpak_openbao" {
  name        = "${var.stack_description}-csb-brokerpak-openbao"
  description = "Additional permissions for the dedicated OpenBao brokerpak"
  policy      = data.aws_iam_policy_document.brokerpak_openbao_govcloud.json
}

resource "aws_iam_user" "brokerpak_openbao" {
  name = "${var.stack_description}-csb-openbao"
}

resource "aws_iam_access_key" "brokerpak_openbao" {
  user = aws_iam_user.brokerpak_openbao.name
}

resource "aws_iam_user_policy_attachment" "brokerpak_openbao" {
  user       = aws_iam_user.brokerpak_openbao.name
  policy_arn = aws_iam_policy.brokerpak_openbao.arn
}
