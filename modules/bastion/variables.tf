variable "project_name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_id" {
  type = string
}

variable "allowed_ip" {
  type = list(string)
}

variable "key_name" {
  type = string
}