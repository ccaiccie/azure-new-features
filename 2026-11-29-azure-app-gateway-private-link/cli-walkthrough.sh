#!/usr/bin/env bash
# Azure CLI walkthrough for Azure Application Gateway Private Link
# Based on Microsoft Learn:
# https://learn.microsoft.com/en-us/azure/application-gateway/private-link-configure
#
# COST WARNING:
# Application Gateway v2, Public IPs, and Private Endpoints bill hourly until
# deleted. Run Step 7 (teardown) as soon as you finish testing.

set -euo pipefail

# ------------------------------------------------------------------------------
# Variables (edit for your lab subscription)
# ------------------------------------------------------------------------------
LOCATION="eastus"
RG="ntlab-agwpl-cli-rg"
PROVIDER_VNET="ntlab-provider-vnet"
APPGW_SUBNET="snet-appgw"
PL_SUBNET="snet-appgw-privatelink"
APPGW_NAME="ntlab-appgw"
PL_CONFIG_NAME="plcfg01"
FRONTEND_IP_NAME="appGwPublicFrontendIp"

CONSUMER_VNET="ntlab-consumer-vnet"
CONSUMER_PE_SUBNET="snet-private-endpoints"
PE_NAME="ntlab-appgw-pe"
PE_CONN_NAME="ntlab-appgw-pl-conn"

# ------------------------------------------------------------------------------
# Step 1: Disable Private Link Service Network Policies on the dedicated subnet
# ------------------------------------------------------------------------------
az network vnet subnet update \
  --name "$PL_SUBNET" \
  --vnet-name "$PROVIDER_VNET" \
  --resource-group "$RG" \
  --disable-private-link-service-network-policies true

# ------------------------------------------------------------------------------
# Step 2: List available Frontend IP configurations (must have an active listener)
# ------------------------------------------------------------------------------
az network application-gateway frontend-ip list \
  --gateway-name "$APPGW_NAME" \
  --resource-group "$RG" \
  --output table

# ------------------------------------------------------------------------------
# Step 3: Add Private Link configuration and associate it with the Frontend IP
# Caution: Enabling or disabling Private Link on an existing gateway causes a
# momentary traffic disruption (< 1 minute). Run during a maintenance window.
# ------------------------------------------------------------------------------
PL_SUBNET_ID=$(az network vnet subnet show \
  --resource-group "$RG" \
  --vnet-name "$PROVIDER_VNET" \
  --name "$PL_SUBNET" \
  --query id --output tsv)

az network application-gateway private-link add \
  --frontend-ip "$FRONTEND_IP_NAME" \
  --name "$PL_CONFIG_NAME" \
  --subnet "$PL_SUBNET_ID" \
  --gateway-name "$APPGW_NAME" \
  --resource-group "$RG"

# Verify Private Link configuration
az network application-gateway private-link list \
  --gateway-name "$APPGW_NAME" \
  --resource-group "$RG" \
  --output table

# ------------------------------------------------------------------------------
# Step 4: Prepare consumer subnet and create the Private Endpoint
# Note: --group-id MUST match the Frontend IP configuration name.
# Note: Application Gateway Private Link has no Alias — use Resource ID.
# ------------------------------------------------------------------------------
az network vnet subnet update \
  --name "$CONSUMER_PE_SUBNET" \
  --vnet-name "$CONSUMER_VNET" \
  --resource-group "$RG" \
  --disable-private-endpoint-network-policies true

APPGW_ID=$(az network application-gateway show \
  --resource-group "$RG" \
  --name "$APPGW_NAME" \
  --query id --output tsv)

az network private-endpoint create \
  --name "$PE_NAME" \
  --resource-group "$RG" \
  --vnet-name "$CONSUMER_VNET" \
  --subnet "$CONSUMER_PE_SUBNET" \
  --group-id "$FRONTEND_IP_NAME" \
  --private-connection-resource-id "$APPGW_ID" \
  --connection-name "$PE_CONN_NAME"

# ------------------------------------------------------------------------------
# Step 5: Inspect Private Endpoint connections (and approve if manual)
# ------------------------------------------------------------------------------
az network private-endpoint-connection list \
  --id "$APPGW_ID" \
  --output table

# For manual connections (e.g., cross-tenant without RBAC), approve by connection ID:
# az network private-endpoint-connection approve \
#   --id "<private-endpoint-connection-resource-id>" \
#   --description "Approved by network technician"

# ------------------------------------------------------------------------------
# Step 6: Inspect Private Endpoint private IP for DNS / client testing
# ------------------------------------------------------------------------------
az network private-endpoint show \
  --resource-group "$RG" \
  --name "$PE_NAME" \
  --query "customDnsConfigs" \
  --output table

# ------------------------------------------------------------------------------
# Step 7: Teardown (removes all billable resources)
# ------------------------------------------------------------------------------
# az group delete --name "$RG" --yes --no-wait
