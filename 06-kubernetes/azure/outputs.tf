output "resource_group" {
  value = azurerm_resource_group.lab.name
}

output "cluster_name" {
  value = azurerm_kubernetes_cluster.lab.name
}

output "node_resource_group" {
  value = azurerm_kubernetes_cluster.lab.node_resource_group
}

output "kubernetes_version" {
  value = azurerm_kubernetes_cluster.lab.kubernetes_version
}
