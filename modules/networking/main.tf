resource "google_compute_network" "vpc_network" {
  name                    = var.vpc_name
  project                 = var.project
  description             = "VPC network for ${var.project}"
  auto_create_subnetworks = false # only the subnets we define
  routing_mode            = "GLOBAL"
}

resource "google_compute_subnetwork" "subnet" {
  name                     = var.subnet_name
  network                  = google_compute_network.vpc_network.id
  project                  = var.project
  region                   = var.region
  ip_cidr_range            = var.subnet_cidr # CIDR range for the subnet. CIDR stands for Classless Inter-Domain Routing, which is a method for allocating IP addresses and routing Internet Protocol packets.
  private_ip_google_access = true            # allows VMs without external IPs to access Google APIs and services
}

resource "google_compute_firewall" "allow_internal" {
  name               = "${var.vpc_name}-allow-internal"
  description        = "Allow internal traffic within the VPC network"
  network            = google_compute_network.vpc_network.id
  project            = var.project
  direction          = "INGRESS"         # allows incoming traffic
  source_ranges      = [var.subnet_cidr] # allows traffic from the subnet's CIDR range
  destination_ranges = [var.subnet_cidr] # allows traffic to the subnet's CIDR range
  allow {
    protocol = "tcp"
  }
}