terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

locals {
  tags = {
    Project   = var.project
    Env       = var.env
    ManagedBy = "terraform"
  }
}

provider "aws" {
  region = var.region
  default_tags { tags = local.tags }
}

data "aws_availability_zones" "available" { state = "available" }
data "aws_ssm_parameter" "al2023" { name = var.ami_ssm_parameter }

module "vpc_a" {
  source            = "../modules/vpc"
  internet_cidr     = var.internet_cidr
  name              = "${var.project}-vpc-a"
  vpc_cidr          = var.vpc_a_cidr
  subnet_cidr       = var.vpc_a_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
}

module "vpc_b" {
  source            = "../modules/vpc"
  internet_cidr     = var.internet_cidr
  name              = "${var.project}-vpc-b"
  vpc_cidr          = var.vpc_b_cidr
  subnet_cidr       = var.vpc_b_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
}

resource "aws_vpc_peering_connection" "a_b" {
  vpc_id      = module.vpc_a.vpc_id
  peer_vpc_id = module.vpc_b.vpc_id
  auto_accept = true
  tags        = { Name = "${var.project}-a-b" }
}

resource "aws_route" "a_to_b" {
  count                     = var.enable_a_to_b_route ? 1 : 0
  route_table_id            = module.vpc_a.route_table_id
  destination_cidr_block    = var.vpc_b_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id
}

resource "aws_route" "b_to_a" {
  route_table_id            = module.vpc_b.route_table_id
  destination_cidr_block    = var.vpc_a_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id
}

resource "aws_security_group" "a" {
  name   = "${var.project}-sg-a"
  vpc_id = module.vpc_a.vpc_id
  tags   = { Name = "${var.project}-sg-a" }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
  }
  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_b_cidr]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.internet_cidr]
  }
}

resource "aws_security_group" "b" {
  name   = "${var.project}-sg-b"
  vpc_id = module.vpc_b.vpc_id
  tags   = { Name = "${var.project}-sg-b" }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
  }
  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_a_cidr]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.internet_cidr]
  }
}

resource "aws_key_pair" "lab" {
  key_name   = "${var.project}-key"
  public_key = file(pathexpand(var.public_key_path))
}

resource "aws_instance" "a" {
  ami                    = nonsensitive(data.aws_ssm_parameter.al2023.value)
  instance_type          = var.instance_type
  subnet_id              = module.vpc_a.subnet_id
  vpc_security_group_ids = [aws_security_group.a.id]
  key_name               = aws_key_pair.lab.key_name
  tags                   = { Name = "${var.project}-ec2-a" }
  root_block_device { tags = local.tags }
  lifecycle { ignore_changes = [ami] }
}

resource "aws_instance" "b" {
  ami                    = nonsensitive(data.aws_ssm_parameter.al2023.value)
  instance_type          = var.instance_type
  subnet_id              = module.vpc_b.subnet_id
  vpc_security_group_ids = [aws_security_group.b.id]
  key_name               = aws_key_pair.lab.key_name
  tags                   = { Name = "${var.project}-ec2-b" }
  root_block_device { tags = local.tags }
  lifecycle { ignore_changes = [ami] }
}

output "ec2_a_public_ip" { value = aws_instance.a.public_ip }
output "ec2_a_private_ip" { value = aws_instance.a.private_ip }
output "ec2_b_public_ip" { value = aws_instance.b.public_ip }
output "ec2_b_private_ip" { value = aws_instance.b.private_ip }
output "peering_id" { value = aws_vpc_peering_connection.a_b.id }
output "vpc_a_id" { value = module.vpc_a.vpc_id }
output "vpc_b_id" { value = module.vpc_b.vpc_id }
