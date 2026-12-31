resource "google_monitoring_alert_policy" "vm_cpu" {
  display_name = "${var.name} VM high CPU"
  combiner     = "OR"
  conditions {
    display_name = "CPU utilization above threshold"
    condition_threshold {
      filter          = "resource.type = \"gce_instance\" AND metric.type = \"compute.googleapis.com/instance/cpu/utilization\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.cpu_threshold
      aggregations {
        alignment_period   = "300s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }
  documentation {
    content   = "Investigate sustained VM CPU utilization."
    mime_type = "text/markdown"
  }
  user_labels = var.labels
}
