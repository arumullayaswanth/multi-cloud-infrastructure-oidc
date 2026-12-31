resource "aws_kms_key" "terraform_state" {
  description         = "Terraform state encryption key"
  enable_key_rotation = true
  # 7 is the AWS minimum. A deleted key waits this many days before removal.
  deletion_window_in_days = 7
}

resource "aws_kms_alias" "terraform_state" {
  name          = "alias/${var.project_name}-terraform-state"
  target_key_id = aws_kms_key.terraform_state.key_id
}
