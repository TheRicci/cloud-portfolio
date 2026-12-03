# Every name the drills need, so they read `terraform output -json` and never search by name.
output "location" {
  value = var.location
}

output "ssh_user" {
  value = "azureuser"
}

output "resource_group" {
  value = azurerm_resource_group.lab.name
}

output "web_public_ip" {
  value = azurerm_public_ip.web.ip_address
}

output "web_private_ip" {
  value = local.hosts.web.ip
}

output "app_private_ip" {
  value = local.hosts.app.ip
}

output "db_private_ip" {
  value = local.hosts.db.ip
}

output "web_subnet_cidr" {
  value = local.cidr.web
}

output "app_subnet_cidr" {
  value = local.cidr.app
}

output "db_subnet_cidr" {
  value = local.cidr.db
}

output "db_nsg_name" {
  value = azurerm_network_security_group.db.name
}

output "app_route_table_name" {
  value = azurerm_route_table.app.name
}

output "app_vm_name" {
  value = azurerm_linux_virtual_machine.host["app"].name
}

output "db_vm_name" {
  value = azurerm_linux_virtual_machine.host["db"].name
}

output "db_nic_name" {
  value = azurerm_network_interface.host["db"].name
}
