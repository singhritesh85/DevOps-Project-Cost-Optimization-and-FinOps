output "k8s_management_instance_ip" {
  description = "The Private IP of the K8S Management Azure VM Instance."
  value       = azurerm_network_interface.vnet_interface_k8s_management_node.private_ip_address
}
output "k8s_management_public_ip" {
  description = "The public IP address of the K8S Management Azure VM instance."
  value       = azurerm_public_ip.public_ip_k8s_management_node.ip_address
}
output "aks_cluster_endpoint" {
  description = "Endpoint for Azure AKS Cluster"
  value       = azurerm_kubernetes_cluster.aks_cluster.fqdn
}
output "aks_cluster_name" {
  description = "Name of the Azure AKS cluster"
  value       = azurerm_kubernetes_cluster.aks_cluster.name
}
output "azure_dns_zone_name" {
  description = "Azure DNS Zone Name"
  value       = azurerm_dns_zone.dns_zone.name
}
output "azure_dns_zone_nameservers" {
  description = "Azure DNS Zone Nameservers"
  value       = azurerm_dns_zone.dns_zone.name_servers
}
output "subnet_id" {
  description = "The ID of the Azure subnet"
  value       = azurerm_subnet.vnet1_subnet.id
}
output "agc_subnet_id" {
  value       = azurerm_subnet.agc_subnet.id
  description = "Delegated subnet ID for ApplicationLoadBalancer."
}
output "agc_identity_client_id" {
  value       = azurerm_user_assigned_identity.aks.client_id
  description = "Client ID for agc-controller Helm chart."
}
output "key_vault_name" {
  description = "Name of the Azure Key Vault created for the orders workload"
  value       = azurerm_key_vault.orders_kv.name
}
output "key_vault_secret_name" {
  description = "Name of the Key Vault secret storing the orders database password"
  value       = azurerm_key_vault_secret.orders_db_password.name
}
output "orders_db_password" {
  description = "Generated database password for the orders workload"
  value       = random_password.orders_db_password.result
}
output "workload_identity_client_id" {
  description = "Client ID of the dedicated User Assigned Managed Identity for database-sa"
  value       = azurerm_user_assigned_identity.database_sa_uami.client_id
}
output "tenant_id" {
  description = "Azure AD (Microsoft Entra ID) tenant ID for the current subscription context"
  value       = data.azurerm_client_config.current.tenant_id
}
