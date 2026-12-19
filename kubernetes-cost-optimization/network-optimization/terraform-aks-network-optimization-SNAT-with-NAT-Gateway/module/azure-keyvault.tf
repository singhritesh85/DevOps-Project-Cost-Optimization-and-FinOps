################################################################################
# Azure Key Vault & Random Secret Generation
################################################################################

resource "random_string" "kv_suffix" {
  length  = 8
  numeric = true
  upper   = false
  lower   = false
  special = false
}

resource "random_password" "orders_db_password" {
  length           = 20
  special          = true
  override_special = "!@#%^*()-_=+"
  min_lower        = 2
  min_upper        = 2
  min_numeric      = 2
  min_special      = 2
}

resource "azurerm_key_vault" "orders_kv" {
  name                       = "kv-orders-${random_string.kv_suffix.result}"
  location                   = azurerm_resource_group.vnetconnection_rg.location
  resource_group_name        = azurerm_resource_group.vnetconnection_rg.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
}

resource "azurerm_role_assignment" "terraform_kv_secrets_officer" {
  scope                = azurerm_key_vault.orders_kv.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_secret" "orders_db_password" {
  name         = "orders-db-password"
  value        = random_password.orders_db_password.result
  key_vault_id = azurerm_key_vault.orders_kv.id
  content_type = "password"

  depends_on = [azurerm_role_assignment.terraform_kv_secrets_officer]
}

################################################################################
# Dedicated Workload Identity for orders Namespace (database-sa)
################################################################################

resource "azurerm_user_assigned_identity" "database_sa_uami" {
  name                = "id-orders-db-sa-uai"
  location            = azurerm_resource_group.vnetconnection_rg.location
  resource_group_name = azurerm_resource_group.vnetconnection_rg.name
}

resource "azurerm_federated_identity_credential" "database_sa_fic" {
  name                      = "${var.prefix}-db-sa-fic"
  user_assigned_identity_id = azurerm_user_assigned_identity.database_sa_uami.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = azurerm_kubernetes_cluster.aks_cluster.oidc_issuer_url
  subject                   = "system:serviceaccount:orders:database-sa"

  depends_on = [azurerm_kubernetes_cluster.aks_cluster]
}

resource "azurerm_role_assignment" "database_sa_kv_secrets_user" {
  scope                = azurerm_key_vault.orders_kv.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.database_sa_uami.principal_id
}
