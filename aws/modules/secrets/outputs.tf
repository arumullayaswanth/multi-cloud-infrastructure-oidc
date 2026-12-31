output "secret_arn" { value = aws_secretsmanager_secret.database.arn }
output "username" { value = var.username }
output "password" {
  value     = random_password.database.result
  sensitive = true
}
