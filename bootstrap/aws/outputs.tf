output "aws_role_arn" {
  description = "Set as AWS_ROLE_ARN in the AWS GitHub environments."
  value       = aws_iam_role.github_terraform.arn
}

output "aws_region" {
  description = "Set as AWS_REGION in the AWS GitHub environments."
  value       = var.aws_region
}

output "state_bucket_name" {
  description = "Set as AWS_TF_STATE_BUCKET in the AWS GitHub environments."
  value       = aws_s3_bucket.terraform_state.id
}

output "state_kms_key_arn" {
  description = "Set as AWS_TF_STATE_KMS_KEY_ARN in the AWS GitHub environments."
  value       = aws_kms_key.terraform_state.arn
}
