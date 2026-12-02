output "lab_enabled" {
  description = "Shows whether the sandbox lab resources are enabled."
  value       = var.enable_lab
}

output "load_balancer_name" {
  description = "Name of the sandbox Standard Load Balancer (null when enable_lab = false)."
  value       = try(azurerm_lb.lab[0].name, null)
}

output "tcp_probe_name" {
  description = "Name of the TCP health probe (null when disabled)."
  value       = try(azurerm_lb_probe.tcp[0].name, null)
}

output "http_probe_name" {
  description = "Name of the HTTP health probe (null when disabled)."
  value       = try(azurerm_lb_probe.http[0].name, null)
}

output "https_probe_name" {
  description = "Name of the HTTPS health probe (null when disabled)."
  value       = try(azurerm_lb_probe.https[0].name, null)
}

output "lb_rule_name" {
  description = "Name of the sample load-balancing rule referencing a probe (null when disabled)."
  value       = try(azurerm_lb_rule.http[0].name, null)
}
