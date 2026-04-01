# VULN: storage account allows public blob access (CKV_AZURE_35)
resource "azurerm_storage_account" "insecure" {
  name                     = "terragoatinsecure"
  resource_group_name      = azurerm_resource_group.terragoat.name
  location                 = azurerm_resource_group.terragoat.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  # VULN: public blob access enabled
  allow_nested_items_to_be_public = true

  # VULN: HTTPS only not enforced (CKV_AZURE_36)
  enable_https_traffic_only = false

  # VULN: minimum TLS 1.0 (CKV_AZURE_44)
  min_tls_version = "TLS1_0"

  # VULN: network rules allow all (CKV_AZURE_35)
  network_rules {
    default_action = "Allow"
    bypass         = ["AzureServices"]
  }
}

# VULN: blob container with public access (CKV_AZURE_34)
resource "azurerm_storage_container" "public" {
  name                  = "public"
  storage_account_name  = azurerm_storage_account.insecure.name
  container_access_type = "blob"
}
