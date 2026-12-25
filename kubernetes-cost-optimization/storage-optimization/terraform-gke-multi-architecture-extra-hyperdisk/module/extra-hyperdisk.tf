######################################### Hyperdisk-For-PostgreSQL ############################################

resource "google_compute_disk" "hyperdisk_data" {
  name = "gke-hyperdisk-for-postgresql"
  type = "hyperdisk-balanced"
  zone = "asia-south1-a"

  size                   = 10
  provisioned_iops       = 3000
  provisioned_throughput = 140
}

################################### Hyperdisk-Balanced-High-Availability-For-MySQL ############################

resource "google_compute_region_disk" "hyperdisk_data" {
  name = "gke-hyperdisk-for-mysql"
  type = "hyperdisk-balanced-high-availability"

  region        = "asia-south1"
  replica_zones = ["asia-south1-a", "asia-south1-b"]

  size                   = 10
  provisioned_iops       = 3000
  provisioned_throughput = 140
}
