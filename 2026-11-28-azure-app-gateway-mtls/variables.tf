variable "enable_application_gateway" {
  description = "Safety switch. Defaults to false so terraform apply creates zero billable Application Gateway or Public IP resources."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the sandbox lab."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group created when enable_application_gateway is true."
  type        = string
  default     = "rg-appgw-mtls-lab"
}

variable "prefix" {
  description = "Short naming prefix for lab resources."
  type        = string
  default     = "mtls-lab"
}

variable "sku_name" {
  description = "Application Gateway v2 SKU. Mutual authentication is supported only on Standard_v2 and WAF_v2."
  type        = string
  default     = "Standard_v2"

  validation {
    condition     = contains(["Standard_v2", "WAF_v2"], var.sku_name)
    error_message = "Mutual authentication requires Standard_v2 or WAF_v2."
  }
}

variable "capacity" {
  description = "Fixed instance count for the sandbox Application Gateway v2."
  type        = number
  default     = 1
}

variable "client_authentication_mode" {
  description = "Mutual TLS mode on the SSL profile: Strict or Passthrough."
  type        = string
  default     = "Strict"

  validation {
    condition     = contains(["Strict", "Passthrough"], var.client_authentication_mode)
    error_message = "client_authentication_mode must be Strict or Passthrough."
  }
}

variable "verify_client_certificate_issuer_dn" {
  description = "Verify immediate issuer DN in Strict mode. Must be false in Passthrough mode."
  type        = bool
  default     = true
}

variable "verify_client_certificate_revocation" {
  description = "Set to OCSP to enable OCSP revocation checks in Strict mode, or null to disable. Must be null in Passthrough mode."
  type        = string
  default     = null

  validation {
    condition     = var.verify_client_certificate_revocation == null || var.verify_client_certificate_revocation == "OCSP"
    error_message = "verify_client_certificate_revocation must be null or OCSP."
  }
}

variable "server_pfx_path" {
  description = "Path to the Base64-ready PFX file for the HTTPS listener server certificate."
  type        = string
  default     = "./certs/server.pfx"
}

variable "server_pfx_password" {
  description = "Password for the HTTPS listener PFX certificate. Supply via terraform.tfvars or TF_VAR_server_pfx_password."
  type        = string
  sensitive   = true
  default     = ""
}

variable "trusted_client_ca_pem_path" {
  description = "Path to the trusted client CA chain PEM or CER file (<= 25 KB, one chain per file, no private key). Used in Strict mode."
  type        = string
  default     = "./certs/client-ca-chain.pem"
}

variable "backend_fqdn" {
  description = "Target backend FQDN for the lab pool (for example, your own test App Service or echo endpoint)."
  type        = string
  default     = "example.com"
}
