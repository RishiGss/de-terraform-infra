# create VPC network and subnets
module "networking" {
  source = "../../modules/networking"

  project     = var.dev_project
  region      = var.region
  vpc_name    = "dev-vpc"
  subnet_name = "dev-subnet-asia-south1"
  subnet_cidr = "10.10.0.0/24"
}