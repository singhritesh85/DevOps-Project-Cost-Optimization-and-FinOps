resource "google_compute_storage_pool" "gke_pool" {
  name                         = "${var.prefix[1]}-gke-hyperdisk-balanced-pool"
  zone                         = "asia-south1-a"
  storage_pool_type            = "hyperdisk-balanced"
  capacity_provisioning_type   = "STANDARD"    ###"ADVANCED"  ### Allows up to 5x total disk capacity vs. pool capacity
  performance_provisioning_type = "STANDARD"   ###"ADVANCED" ### Allows up to 5x total disk IOPS/throughput vs. pool performance
  pool_provisioned_capacity_gb = 10240         ### 10 TiB minimum pool size
  pool_provisioned_iops        = 10000
  pool_provisioned_throughput  = 1024
  deletion_protection          = false
}
