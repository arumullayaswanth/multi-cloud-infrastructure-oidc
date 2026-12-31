output "workspace_id" { value = azurerm_log_analytics_workspace.this.id }
output "vm_cpu_alert_id" { value = azurerm_monitor_metric_alert.vm_cpu.id }
