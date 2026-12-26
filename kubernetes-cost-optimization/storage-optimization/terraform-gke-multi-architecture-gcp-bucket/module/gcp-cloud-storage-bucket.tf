resource "google_storage_bucket" "log_archive" {
  name     = "${var.prefix[1]}-cloud-bucket"
  location = google_container_cluster.gke_cluster.location

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  force_destroy = true

  ### Transition to NEARLINE after 30 days
  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  ### Transition to COLDLINE after 90 days
  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }

  ### Permanently delete objects after 365 days
  lifecycle_rule {
    condition {
      age = 365
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    workload = "httpd-logging"
    managed  = "terraform"
  }
}

resource "google_storage_bucket_iam_member" "gke_log_writer" {
  bucket = google_storage_bucket.log_archive.name
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${var.project_name}.svc.id.goog[dexter/default]"
}
