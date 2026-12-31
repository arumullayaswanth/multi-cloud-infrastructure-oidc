resource "random_password" "database" {
  length  = 24
  special = true
  # RDS rejects / @ " and space in the master password, so @ is left out.
  override_special = "!#$%&*+-=?^_"
}

resource "aws_secretsmanager_secret" "database" {
  name_prefix             = "${var.name}-database-"
  recovery_window_in_days = var.recovery_window_in_days
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "database" {
  secret_id = aws_secretsmanager_secret.database.id
  secret_string = jsonencode({
    username = var.username
    password = random_password.database.result
  })
}
