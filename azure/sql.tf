# VULN: Azure SQL server with no firewall restrictions
resource "azurerm_mssql_server" "insecure" {
  name                         = "terragoat-sql"
  resource_group_name          = azurerm_resource_group.terragoat.name
  location                     = azurerm_resource_group.terragoat.location
  version                      = "12.0"
  administrator_login          = "sqladmin"
  # VULN: hardcoded password
  administrator_login_password = "P@ssw0rd123!"

  # VULN: no Azure AD admin
  # azuread_administrator { ... }

  # VULN: public network access enabled (CKV_AZURE_113)
  public_network_access_enabled = true
}

# VULN: firewall rule allows all Azure IPs (CKV_AZURE_11)
resource "azurerm_mssql_firewall_rule" "allow_azure" {
  name             = "AllowAllAzureIPs"
  server_id        = azurerm_mssql_server.insecure.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "255.255.255.255"
}

resource "azurerm_mssql_database" "insecure" {
  name      = "terragoatdb"
  server_id = azurerm_mssql_server.insecure.id
  sku_name  = "Basic"

  # VULN: no TDE with CMEK (CKV_AZURE_28)
  # VULN: no auditing (CKV_AZURE_23)
  # VULN: no threat detection (CKV_AZURE_24)
}
