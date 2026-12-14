# Preserve terraform address history
moved {
  from = aws_iam_user.csb
  to   = aws_iam_user.brokerpak_aws_ses
}

moved {
  from = aws_iam_access_key.csb_v2
  to   = aws_iam_access_key.brokerpak_aws_ses
}

moved {
  from = aws_iam_user_policy_attachment.csb_policies
  to   = aws_iam_user_policy_attachment.brokerpak_aws_ses
}
