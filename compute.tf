resource "azurerm_resource_group" "rg_compute" {
  name     = "rg-compute-identity-prod"
  location = "East US"
}

# 1. Create a User-Assigned Managed Identity
resource "azurerm_user_assigned_identity" "vm_identity" {
  name                = "id-webapp-compute-prod"
  location            = azurerm_resource_group.rg_compute.location
  resource_group_name = azurerm_resource_group.rg_compute.name
}

# 2. Create a Target Resource (e.g., Storage Account for Application Data)
resource "azurerm_storage_account" "app_storage" {
  name                     = "stappdataidentityprod26"
  resource_group_name      = azurerm_resource_group.rg_compute.name
  location                 = azurerm_resource_group.rg_compute.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
}

# 3. Enforce Least-Privilege IAM: Bind Identity to Storage Account via RBAC
resource "azurerm_role_assignment" "identity_storage_reader" {
  scope                = azurerm_storage_account.app_storage.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.vm_identity.principal_id
}