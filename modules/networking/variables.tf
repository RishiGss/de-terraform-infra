variable "project" {
  description = "The GCP project ID where the VPC network and subnets will be created"
  type        = string
}

variable "region" {
  description = "The default region to deploy the VPC network and subnets in"
  type        = string
}

variable "vpc_name" {
  description = "The name of the VPC network to be created"
  type        = string
}

variable "subnet_name" {
  description = "The name of the subnet to be created within the VPC network"
  type        = string
}

variable "subnet_cidr" {
  description = "The CIDR range for the subnet to be created within the VPC network"
  type        = string
}