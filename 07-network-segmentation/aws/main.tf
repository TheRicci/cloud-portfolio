locals {
  name = "net-lab-${var.session_id}"

  cidr = {
    vpc = "10.40.0.0/16"
    web = "10.40.0.0/24"
    app = "10.40.1.0/24"
    db  = "10.40.2.0/24"
  }

  hosts = {
    web = { ip = "10.40.0.10", port = 80, public = true }
    app = { ip = "10.40.1.10", port = 8080, public = false }
    db  = { ip = "10.40.2.10", port = 5432, public = false }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

# Ubuntu 24.04 LTS. Verify this parameter name and that the instance type is offered in the chosen zone.
data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# ---------------------------------------------------------------- network
resource "aws_vpc" "lab" {
  cidr_block           = local.cidr.vpc
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = local.name }
}

resource "aws_internet_gateway" "lab" {
  vpc_id = aws_vpc.lab.id

  tags = { Name = local.name }
}

# One zone for all three subnets, to keep the layout simple.
resource "aws_subnet" "tier" {
  for_each = toset(["web", "app", "db"])

  vpc_id                  = aws_vpc.lab.id
  availability_zone       = data.aws_availability_zones.available.names[0]
  cidr_block              = local.cidr[each.key]
  map_public_ip_on_launch = each.key == "web"

  tags = { Name = "${local.name}-${each.key}" }
}

# The public route table goes to the internet gateway. The private one has only the local route.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab.id
  }

  tags = { Name = "${local.name}-public" }
}

resource "aws_route_table" "private" {
  for_each = toset(["app", "db"])

  vpc_id = aws_vpc.lab.id

  tags = { Name = "${local.name}-private-${each.key}" }
}

resource "aws_route_table_association" "web" {
  subnet_id      = aws_subnet.tier["web"].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  for_each = toset(["app", "db"])

  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = aws_route_table.private[each.key].id
}

# Network ACLs stay at their default (allow all) in the baseline. Drill B changes one.

# ---------------------------------------------------------------- security groups
resource "aws_security_group" "tier" {
  for_each = toset(["web", "app", "db"])

  name        = "${local.name}-${each.key}"
  description = "${each.key} tier"
  vpc_id      = aws_vpc.lab.id

  tags = { Name = "${local.name}-${each.key}" }
}

# web: 80 and 22 from your address only
resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.tier["web"].id
  description       = "http from the operator"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = var.allowed_cidr
}

resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.tier["web"].id
  description       = "ssh from the operator"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = var.allowed_cidr
}

# app and db rules name the source security group, not a CIDR
resource "aws_vpc_security_group_ingress_rule" "app_service" {
  security_group_id            = aws_security_group.tier["app"].id
  description                  = "8080 from web"
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
  referenced_security_group_id = aws_security_group.tier["web"].id
}

resource "aws_vpc_security_group_ingress_rule" "app_ssh" {
  security_group_id            = aws_security_group.tier["app"].id
  description                  = "ssh from web"
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
  referenced_security_group_id = aws_security_group.tier["web"].id
}

resource "aws_vpc_security_group_ingress_rule" "db_service" {
  security_group_id            = aws_security_group.tier["db"].id
  description                  = "5432 from app"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.tier["app"].id
}

resource "aws_vpc_security_group_ingress_rule" "db_ssh" {
  security_group_id            = aws_security_group.tier["db"].id
  description                  = "ssh from web"
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
  referenced_security_group_id = aws_security_group.tier["web"].id
}

# Terraform removes the default allow-all egress rule, so it is written out. What stops the private
# tiers from reaching the internet is the route table, and what stops them reaching each other is
# the destination's inbound rules.
resource "aws_vpc_security_group_egress_rule" "all" {
  for_each = aws_security_group.tier

  security_group_id = each.value.id
  description       = "all outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# ---------------------------------------------------------------- hosts
resource "aws_key_pair" "lab" {
  key_name   = local.name
  public_key = var.ssh_public_key
}

resource "aws_instance" "host" {
  for_each = local.hosts

  ami                         = data.aws_ssm_parameter.ubuntu.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.tier[each.key].id
  private_ip                  = each.value.ip
  vpc_security_group_ids      = [aws_security_group.tier[each.key].id]
  associate_public_ip_address = each.value.public
  key_name                    = aws_key_pair.lab.key_name

  user_data = templatefile("${path.module}/../common/cloud-init.yaml.tftpl", {
    role = each.key
    port = each.value.port
  })

  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  tags = { Name = "${local.name}-${each.key}" }
}
