output "location" {
  value = var.location
}

output "ssh_user" {
  value = "azureuser"
}

output "resource_group" {
  value = azurerm_resource_group.lab.name
}

output "jump_public_ip" {
  value = azurerm_public_ip.jump.ip_address
}

output "client_private_ip" {
  value = azurerm_network_interface.client.private_ip_address
}

output "storage_account" {
  value = azurerm_storage_account.lab.name
}

output "vnet_id" {
  value = azurerm_virtual_network.lab.id
}

output "private_zone_name" {
  value = azurerm_private_dns_zone.blob.name
}

output "private_zone_link_name" {
  value = azurerm_private_dns_zone_virtual_network_link.blob.name
}

output "private_endpoint_ip" {
  value = azurerm_private_endpoint.blob.private_service_connection[0].private_ip_address
}

output "endpoint_subnet_cidr" {
  value = azurerm_subnet.endpoint.address_prefixes[0]
}

output "private_nsg_name" {
  value = azurerm_network_security_group.private.name
}
