output "secret_id" {
  value = google_secret_manager_secret.database.id
}

output "username" {
  value = var.username
}

output "password" {
  value     = random_password.database.result
  sensitive = true
}
