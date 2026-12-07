# One EC2 host for the whole Noah's Ark demo stack: broker, SITL, fleet, health, SOS API, gateway and the web
# frontends (landing + Ark Command), all behind Caddy. Bedrock credentials come from the instance
# role, so no AWS keys go into .env.

terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.60"
    }
  }
}

provider "aws" {
  region = var.region
}

locals {
  bedrock_region = var.bedrock_region != "" ? var.bedrock_region : var.region
  domain         = var.domain != "" ? var.domain : "${aws_eip.ark.public_ip}.nip.io"
  tags = {
    Project = "noah-ark"
    Demo    = "true"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_vpc" "ark" {
  cidr_block           = "10.42.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = merge(local.tags, { Name = var.instance_name })
}

resource "aws_internet_gateway" "ark" {
  vpc_id = aws_vpc.ark.id
  tags   = merge(local.tags, { Name = var.instance_name })
}

resource "aws_subnet" "ark" {
  vpc_id                  = aws_vpc.ark.id
  cidr_block              = "10.42.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags                    = merge(local.tags, { Name = var.instance_name })
}

resource "aws_route_table" "ark" {
  vpc_id = aws_vpc.ark.id
  tags   = merge(local.tags, { Name = var.instance_name })

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.ark.id
  }
}

resource "aws_route_table_association" "ark" {
  subnet_id      = aws_subnet.ark.id
  route_table_id = aws_route_table.ark.id
}

resource "aws_security_group" "ark" {
  name        = "${var.instance_name}-web"
  description = "Noah Ark demo: SSH, HTTP and HTTPS only" # EC2 rejects apostrophes here
  vpc_id      = aws_vpc.ark.id
  tags        = merge(local.tags, { Name = var.instance_name })

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    description = "Caddy HTTP (ACME challenge + redirect)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Caddy HTTPS (API and MQTT over WebSocket)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_key_pair" "ark" {
  key_name   = "${var.instance_name}-key"
  public_key = file(pathexpand(var.ssh_public_key_path))
  tags       = local.tags
}

resource "aws_iam_role" "ark" {
  name = "${var.instance_name}-ec2"
  tags = local.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "bedrock" {
  name = "${var.instance_name}-bedrock"
  role = aws_iam_role.ark.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "bedrock:InvokeModel",
        "bedrock:InvokeModelWithResponseStream",
        "bedrock:Converse",
        "bedrock:ConverseStream",
        "bedrock:ListFoundationModels",
      ]
      Resource = "*"
    }]
  })
}

resource "aws_iam_instance_profile" "ark" {
  name = "${var.instance_name}-ec2"
  role = aws_iam_role.ark.name
  tags = local.tags
}

resource "aws_eip" "ark" {
  domain = "vpc"
  tags   = merge(local.tags, { Name = var.instance_name })
}

resource "aws_instance" "ark" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.ark.id
  vpc_security_group_ids = [aws_security_group.ark.id]
  key_name               = aws_key_pair.ark.key_name
  iam_instance_profile   = aws_iam_instance_profile.ark.name
  tags                   = merge(local.tags, { Name = var.instance_name })

  # The setup script needs outbound internet; make sure the route exists first.
  depends_on = [aws_route_table_association.ark]

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2; boto3 in the containers uses it for the instance role
    http_put_response_hop_limit = 2          # the Docker bridge adds a hop; at 1 containers get no role credentials
  }

  root_block_device {
    volume_size = var.volume_gb
    volume_type = "gp3"
  }

  user_data_replace_on_change = true
  user_data = templatefile("${path.module}/user-data.sh.tftpl", {
    operator_password_b64 = base64encode(var.operator_password)
    domain                = local.domain
    public_ip             = aws_eip.ark.public_ip
    duckdns_subdomain     = var.duckdns_subdomain
    duckdns_token         = var.duckdns_token
    repo_url              = var.repo_url
    repo_branch           = var.repo_branch
    sim_cpus              = var.sim_cpus
    bedrock_model_id      = var.bedrock_model_id
    bedrock_region        = local.bedrock_region
  })
}

resource "aws_eip_association" "ark" {
  instance_id   = aws_instance.ark.id
  allocation_id = aws_eip.ark.id
}
