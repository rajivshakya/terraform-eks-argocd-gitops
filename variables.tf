########################################
# ROOT VARIABLES
########################################

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnets" {
  description = "List of public subnet CIDRs"
  type        = list(string)
}

variable "private_subnets" {
  description = "List of private subnet CIDRs"
  type        = list(string)
}

variable "azs" {
  description = "Availability Zones"
  type        = list(string)
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "key_name" {
  type = string
}

# allowed IP for bastion SSH
variable "allowed_ip" {
  type = list(string)
}
variable "region" {
  type = string
}

