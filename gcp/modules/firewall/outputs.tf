output "internal_rule_id" { value = google_compute_firewall.internal.id }
output "https_rule_id" { value = try(google_compute_firewall.https[0].id, null) }
