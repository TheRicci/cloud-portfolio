output "region" {
  value = var.region
}

output "ssh_user" {
  value = "ec2-user"
}

output "jump_public_ip" {
  value = aws_instance.jump.public_ip
}

output "client_private_ip" {
  value = aws_instance.client.private_ip
}

output "bucket" {
  value = aws_s3_bucket.lab.bucket
}

output "private_subnet_cidr" {
  value = aws_subnet.private.cidr_block
}

output "vpc_cidr" {
  value = aws_vpc.lab.cidr_block
}

output "s3_endpoint_id" {
  value = aws_vpc_endpoint.s3.id
}

output "sts_endpoint_id" {
  value = aws_vpc_endpoint.sts.id
}

output "private_route_table_id" {
  value = aws_route_table.private.id
}

output "endpoint_security_group_id" {
  value = aws_security_group.endpoint.id
}

output "endpoint_rule_id" {
  value = aws_vpc_security_group_ingress_rule.endpoint_https.id
}
