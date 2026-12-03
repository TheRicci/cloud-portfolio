# Every ID the drills need, so they read `terraform output -json` and never search by name.
output "region" {
  value = var.region
}

output "ssh_user" {
  value = "ubuntu"
}

output "vpc_id" {
  value = aws_vpc.lab.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.lab.id
}

output "web_public_ip" {
  value = aws_instance.host["web"].public_ip
}

output "web_private_ip" {
  value = aws_instance.host["web"].private_ip
}

output "app_private_ip" {
  value = aws_instance.host["app"].private_ip
}

output "db_private_ip" {
  value = aws_instance.host["db"].private_ip
}

output "web_sg_id" {
  value = aws_security_group.tier["web"].id
}

output "app_sg_id" {
  value = aws_security_group.tier["app"].id
}

output "db_sg_id" {
  value = aws_security_group.tier["db"].id
}

output "web_subnet_cidr" {
  value = aws_subnet.tier["web"].cidr_block
}

output "app_subnet_cidr" {
  value = aws_subnet.tier["app"].cidr_block
}

output "db_subnet_cidr" {
  value = aws_subnet.tier["db"].cidr_block
}

output "db_subnet_id" {
  value = aws_subnet.tier["db"].id
}

output "db_route_table_id" {
  value = aws_route_table.private["db"].id
}

output "web_eni_id" {
  value = aws_instance.host["web"].primary_network_interface_id
}

output "app_eni_id" {
  value = aws_instance.host["app"].primary_network_interface_id
}

output "db_eni_id" {
  value = aws_instance.host["db"].primary_network_interface_id
}

output "db_instance_id" {
  value = aws_instance.host["db"].id
}
