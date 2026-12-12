variable "region" { default = "ap-southeast-1" }
variable "project" { default = "vpc-peering" }
variable "env" { default = "lab" }
variable "vpc_a_cidr" { default = "10.0.0.0/16" }
variable "vpc_a_subnet_cidr" { default = "10.0.1.0/24" }
variable "vpc_b_cidr" { default = "10.1.0.0/16" }
variable "vpc_b_subnet_cidr" { default = "10.1.1.0/24" }
variable "public_key_path" { default = "~/.ssh/tf-lab.pub" }
variable "enable_a_to_b_route" { default = true }

variable "ami_ssm_parameter" {
  default = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

variable "my_ip" {
  type = string
  validation {
    condition     = can(cidrhost("${var.my_ip}/32", 0)) && var.my_ip != "0.0.0.0"
    error_message = "my_ip must be a single IPv4 address."
  }
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
  validation {
    condition     = contains(["t3.micro", "t2.micro"], var.instance_type)
    error_message = "Use a free-tier-eligible instance type."
  }
}
variable "internet_cidr" { default = "0.0.0.0/0" }
