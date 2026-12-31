output "network_id" {
  value = module.vpc.network_id
}

output "vm_name" {
  value = module.vm.instance_name
}

output "gke_cluster_name" {
  value = module.gke.cluster_name
}

output "bucket_name" {
  value = module.storage.bucket_name
}

output "sql_private_ip" {
  value = module.sql.private_ip_address
}

output "registry_name" {
  value = module.registry.repository_name
}

output "database_secret_id" {
  value = module.secrets.secret_id
}
