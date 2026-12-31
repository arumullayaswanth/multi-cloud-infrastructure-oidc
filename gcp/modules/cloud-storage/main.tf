resource "random_id" "suffix" { byte_length = 4 }

resource "google_storage_bucket" "this" {
  name                        = "${var.name}-${random_id.suffix.hex}"
  location                    = var.location
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = var.force_destroy
  versioning {
    enabled = true
  }
  labels = var.labels
}
