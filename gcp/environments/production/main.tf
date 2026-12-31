locals {
  environment = "production"
  name        = "${var.project_name}-${local.environment}"

  labels = {
    project     = var.project_name
    environment = local.environment
    env         = "prod"
    cost_center = var.cost_center
    managed_by  = "terraform"
  }

  services = toset([
    "artifactregistry.googleapis.com",
    "compute.googleapis.com",
    "container.googleapis.com",
    "monitoring.googleapis.com",
    "secretmanager.googleapis.com",
    "servicenetworking.googleapis.com",
    "sqladmin.googleapis.com",
  ])
}

resource "google_project_service" "required" {
  for_each           = local.services
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

module "vpc" {
  source        = "../../modules/vpc"
  name          = local.name
  region        = var.region
  subnet_cidr   = "10.40.0.0/20"
  pods_cidr     = "10.50.0.0/16"
  services_cidr = "10.60.0.0/20"
  depends_on    = [google_project_service.required]
}

module "firewall" {
  source        = "../../modules/firewall"
  name          = local.name
  network_name  = module.vpc.network_name
  internal_cidr = "10.40.0.0/20"
}

module "secrets" {
  source     = "../../modules/secrets"
  name       = local.name
  labels     = local.labels
  depends_on = [google_project_service.required]
}

module "storage" {
  source   = "../../modules/cloud-storage"
  name     = local.name
  location = var.region
  labels   = local.labels
  # Destroy deletes the bucket even when it holds files.
  force_destroy = !var.deletion_protection
}

module "registry" {
  source     = "../../modules/artifact-registry"
  name       = local.name
  location   = var.region
  labels     = local.labels
  depends_on = [google_project_service.required]
}

module "vm" {
  source        = "../../modules/compute-engine"
  name          = "${local.name}-vm"
  zone          = var.zone
  machine_type  = var.vm_machine_type
  subnetwork_id = module.vpc.subnetwork_id
  labels        = local.labels
}

module "gke" {
  source              = "../../modules/gke"
  name                = "${local.name}-gke"
  project_id          = var.project_id
  region              = var.region
  network_id          = module.vpc.network_id
  subnetwork_id       = module.vpc.subnetwork_id
  machine_type        = var.gke_machine_type
  node_zones          = var.gke_node_zones
  node_count          = var.gke_nodes_per_zone
  deletion_protection = var.deletion_protection
  labels              = local.labels
  depends_on          = [google_project_service.required]
}

module "sql" {
  source              = "../../modules/cloud-sql"
  name                = "${local.name}-postgres"
  region              = var.region
  network_id          = module.vpc.network_id
  username            = module.secrets.username
  password            = module.secrets.password
  tier                = var.sql_tier
  high_availability   = var.sql_high_availability
  deletion_protection = var.deletion_protection
  labels              = local.labels
  depends_on          = [google_project_service.required]
}

module "monitoring" {
  source     = "../../modules/monitoring"
  name       = local.name
  labels     = local.labels
  depends_on = [google_project_service.required]
}
