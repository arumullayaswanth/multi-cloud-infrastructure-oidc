resource "aws_iam_role" "github_terraform" {
  name                 = var.deployment_role_name
  description          = "GitHub Actions Terraform deployment role"
  assume_role_policy   = data.aws_iam_policy_document.github_trust.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "deployment" {
  statement {
    sid = "ManageInfrastructureServices"
    actions = [
      "cloudwatch:*",
      "ec2:*",
      "ecr:*",
      "eks:*",
      "logs:*",
      "rds:*",
      "s3:*",
      "secretsmanager:*"
    ]
    resources = ["*"]
  }

  statement {
    sid = "ReadAccountMetadata"
    actions = [
      "iam:GetRole",
      "iam:GetRolePolicy",
      "iam:ListAttachedRolePolicies",
      "iam:ListRolePolicies",
      "iam:ListRoles",
      "sts:GetCallerIdentity"
    ]
    resources = ["*"]
  }

  statement {
    sid = "ManageProjectRoles"
    actions = [
      "iam:AttachRolePolicy",
      "iam:CreateInstanceProfile",
      "iam:CreateRole",
      "iam:DeleteInstanceProfile",
      "iam:DeleteRole",
      "iam:DeleteRolePolicy",
      "iam:DetachRolePolicy",
      "iam:GetInstanceProfile",
      "iam:PassRole",
      "iam:PutRolePolicy",
      "iam:RemoveRoleFromInstanceProfile",
      "iam:AddRoleToInstanceProfile",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:UpdateAssumeRolePolicy"
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:instance-profile/${var.project_name}-*",
      "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/${var.project_name}-*"
    ]
  }

  statement {
    sid       = "UseStateKey"
    actions   = ["kms:Decrypt", "kms:DescribeKey", "kms:Encrypt", "kms:GenerateDataKey"]
    resources = [aws_kms_key.terraform_state.arn]
  }
}

resource "aws_iam_policy" "deployment" {
  name        = "${var.project_name}-terraform-deployment"
  description = "Service-scoped permissions for this repository's Terraform deployment role"
  policy      = data.aws_iam_policy_document.deployment.json
}

resource "aws_iam_role_policy_attachment" "deployment" {
  role       = aws_iam_role.github_terraform.name
  policy_arn = aws_iam_policy.deployment.arn
}
