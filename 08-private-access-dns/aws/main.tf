locals {
  name = "pa-lab-${var.session_id}"
}

data "aws_availability_zones" "available" {
  state = "available"
}

# Amazon Linux 2023 ships with the AWS CLI, so the private host needs nothing installed.
# Verify this parameter name; it is the "latest" alias for the default kernel.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

# ---------------------------------------------------------------- network
# DNS support and DNS hostnames must both be on, or the interface endpoint's private DNS cannot work.
resource "aws_vpc" "lab" {
  cidr_block           = "10.50.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = local.name }
}

resource "aws_internet_gateway" "lab" {
  vpc_id = aws_vpc.lab.id

  tags = { Name = local.name }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.lab.id
  availability_zone       = data.aws_availability_zones.available.names[0]
  cidr_block              = "10.50.0.0/24"
  map_public_ip_on_launch = true

  tags = { Name = "${local.name}-public" }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.lab.id
  availability_zone = data.aws_availability_zones.available.names[0]
  cidr_block        = "10.50.1.0/24"

  tags = { Name = "${local.name}-private" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab.id
  }

  tags = { Name = "${local.name}-public" }
}

# The private route table has no internet route at all. The S3 gateway endpoint adds its own route.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.lab.id

  tags = { Name = "${local.name}-private" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# ---------------------------------------------------------------- security groups
resource "aws_security_group" "jump" {
  name        = "${local.name}-jump"
  description = "SSH from the tester only"
  vpc_id      = aws_vpc.lab.id

  ingress {
    description = "SSH from the tester"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  egress {
    description = "Outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name}-jump" }
}

resource "aws_security_group" "client" {
  name        = "${local.name}-client"
  description = "SSH from the jump host only"
  vpc_id      = aws_vpc.lab.id

  ingress {
    description     = "SSH from the jump host"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.jump.id]
  }

  egress {
    description = "Outbound (there is no route to the internet, only to the endpoints)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name}-client" }
}

resource "aws_security_group" "endpoint" {
  name        = "${local.name}-endpoint"
  description = "HTTPS to the interface endpoint from inside the VPC"
  vpc_id      = aws_vpc.lab.id

  tags = { Name = "${local.name}-endpoint" }
}

# A separate rule resource so that drill C can remove exactly this rule by its ID.
resource "aws_vpc_security_group_ingress_rule" "endpoint_https" {
  security_group_id = aws_security_group.endpoint.id
  description       = "HTTPS from inside the VPC"
  cidr_ipv4         = aws_vpc.lab.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# ---------------------------------------------------------------- the two private paths
# Gateway endpoint: works by adding a route to the private route table. DNS is not involved.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.lab.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = { Name = "${local.name}-s3" }
}

# Interface endpoint: a network interface in the private subnet. Private DNS makes the normal
# service name resolve to that interface's private address, for the whole VPC.
resource "aws_vpc_endpoint" "sts" {
  vpc_id              = aws_vpc.lab.id
  service_name        = "com.amazonaws.${var.region}.sts"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private.id]
  security_group_ids  = [aws_security_group.endpoint.id]
  private_dns_enabled = true

  tags = { Name = "${local.name}-sts" }
}

# ---------------------------------------------------------------- data
resource "aws_s3_bucket" "lab" {
  bucket        = "${local.name}-${random_string.suffix.result}"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "lab" {
  bucket                  = aws_s3_bucket.lab.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "allowed" {
  bucket       = aws_s3_bucket.lab.id
  key          = "allowed/hello.txt"
  content      = "private-access-lab"
  content_type = "text/plain"
}

resource "aws_s3_object" "secret" {
  bucket       = aws_s3_bucket.lab.id
  key          = "secret/hello.txt"
  content      = "not-for-the-client"
  content_type = "text/plain"
}

# ---------------------------------------------------------------- identity for the private host
data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "client" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.lab.arn}/allowed/*"]
  }

  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.lab.arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["allowed/*"]
    }
  }
}

resource "aws_iam_role" "client" {
  name               = "${local.name}-client"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

resource "aws_iam_role_policy" "client" {
  name   = "allowed-prefix-only"
  role   = aws_iam_role.client.id
  policy = data.aws_iam_policy_document.client.json
}

resource "aws_iam_instance_profile" "client" {
  name = "${local.name}-client"
  role = aws_iam_role.client.name
}

# ---------------------------------------------------------------- hosts
resource "aws_key_pair" "lab" {
  key_name   = local.name
  public_key = var.ssh_public_key
}

resource "aws_instance" "jump" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.jump.id]
  key_name                    = aws_key_pair.lab.key_name
  associate_public_ip_address = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  tags = { Name = "${local.name}-jump" }
}

resource "aws_instance" "client" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.client.id]
  key_name               = aws_key_pair.lab.key_name
  iam_instance_profile   = aws_iam_instance_profile.client.name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  tags = { Name = "${local.name}-client" }

  depends_on = [aws_vpc_endpoint.s3, aws_vpc_endpoint.sts]
}
