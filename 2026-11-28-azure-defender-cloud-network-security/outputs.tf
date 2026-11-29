output "resource_group_name" {
  description = "Lab resource group name."
  value       = azurerm_resource_group.lab.name
}

output "vm_name" {
  description = "Lab VM name."
  value       = azurerm_linux_virtual_machine.lab.name
}

output "public_ip_address" {
  description = "Public IP assigned to the lab VM."
  value       = azurerm_public_ip.lab.ip_address
}

output "nsg_name" {
  description = "Network Security Group attached to the lab VM NIC."
  value       = azurerm_network_security_group.lab.name
}

output "ssh_rule_mode" {
  description = "Current NSG inbound SSH rule posture."
  value       = var.allow_open_ssh ? "EXPOSED (TCP 22 open to *)" : "FIXED (TCP 22 restricted to ${var.trusted_admin_cidr})"
}

output "defender_cspm_enabled_by_lab" {
  description = "Whether this lab enabled the paid subscription-wide Defender CSPM plan."
  value       = var.enable_defender_cspm
}
