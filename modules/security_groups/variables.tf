variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed for SSH access"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of public subnets for NACL association"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "IDs of private subnets for NACL association"
  type        = list(string)
}
