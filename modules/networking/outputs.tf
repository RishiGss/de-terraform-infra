output "vpc_network_output" {
  value = {
    vpc_name    = google_compute_network.vpc_network.name
    vpc_id      = google_compute_network.vpc_network.id
    subnet_name = google_compute_subnetwork.subnet.name
    subnet_id   = google_compute_subnetwork.subnet.id # needed for dataproc jobs
  }
}