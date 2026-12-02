# Safe-by-default Azure Load Balancer Health Probes lab.
# Every enable_* flag defaults to false so zero billable resources are created unless you opt in.
# Do NOT attach this lab to a production Load Balancer or modify production health probes.

resource "azurerm_resource_group" "lab" {
  count    = var.enable_lab ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_public_ip" "lab" {
  count               = var.enable_lab ? 1 : 0
  name                = var.public_ip_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_lb" "lab" {
  count               = var.enable_lab ? 1 : 0
  name                = var.lb_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "fe-public-lab"
    public_ip_address_id = azurerm_public_ip.lab[0].id
  }
}

resource "azurerm_lb_backend_address_pool" "lab" {
  count           = var.enable_lab ? 1 : 0
  name            = "bepool-lab"
  loadbalancer_id = azurerm_lb.lab[0].id
}

# TCP health probe: 3-way TCP handshake open, 4-way close.
resource "azurerm_lb_probe" "tcp" {
  count               = var.enable_lab && var.enable_tcp_probe ? 1 : 0
  name                = "probe-tcp-80"
  loadbalancer_id     = azurerm_lb.lab[0].id
  protocol            = "Tcp"
  port                = 80
  interval_in_seconds = var.probe_interval_seconds
  number_of_probes    = var.probe_number_of_probes
}

# HTTP health probe: HTTP GET to relative path, expects HTTP 200 OK within timeout.
resource "azurerm_lb_probe" "http" {
  count               = var.enable_lab && var.enable_http_probe ? 1 : 0
  name                = "probe-http-80"
  loadbalancer_id     = azurerm_lb.lab[0].id
  protocol            = "Http"
  port                = 80
  request_path        = var.http_request_path
  interval_in_seconds = var.probe_interval_seconds
  number_of_probes    = var.probe_number_of_probes
}

# HTTPS health probe: HTTP GET over TLS (requires SHA-256 minimum signature hash in cert chain; Standard SKU only).
resource "azurerm_lb_probe" "https" {
  count               = var.enable_lab && var.enable_https_probe ? 1 : 0
  name                = "probe-https-443"
  loadbalancer_id     = azurerm_lb.lab[0].id
  protocol            = "Https"
  port                = 443
  request_path        = var.http_request_path
  interval_in_seconds = var.probe_interval_seconds
  number_of_probes    = var.probe_number_of_probes
}

# Load-balancing rule: a health probe must be referenced by at least one rule to take effect.
resource "azurerm_lb_rule" "http" {
  count                          = var.enable_lab && var.enable_lb_rule && (var.enable_http_probe || var.enable_tcp_probe) ? 1 : 0
  name                           = "rule-http-80"
  loadbalancer_id                = azurerm_lb.lab[0].id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "fe-public-lab"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.lab[0].id]
  probe_id                       = var.enable_http_probe ? azurerm_lb_probe.http[0].id : azurerm_lb_probe.tcp[0].id
}
