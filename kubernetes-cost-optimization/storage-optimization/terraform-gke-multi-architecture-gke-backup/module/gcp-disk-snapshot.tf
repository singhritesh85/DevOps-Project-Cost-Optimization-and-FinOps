resource "google_compute_resource_policy" "disk_snapshot_policy" {
  count  = length(google_compute_instance.vm_instance)
  name   = "vm-${count.index}-root-disk-snapshot-policy"
  region = replace(google_compute_instance.vm_instance[count.index].zone, "/-[a-z]+$/", "")

  snapshot_schedule_policy {
    schedule {
      hourly_schedule {
        hours_in_cycle = 12      # Runs every 12 hours
        start_time     = "06:00" # 06:00 and 18:00 UTC = 11:30 AM and 11:30 PM IST
      }
    }

    retention_policy {
      max_retention_days    = 30                    # Keep snapshots for 30 days
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS" # Keep scheduled snapshots if source disk is deleted
    }

    snapshot_properties {
      storage_locations = [replace(google_compute_instance.vm_instance[count.index].zone, "/-[a-z]+$/", "")]
    }
  }
}

resource "google_compute_disk_resource_policy_attachment" "snapshot_attachment" {
  count = length(google_compute_instance.vm_instance)
  name  = google_compute_resource_policy.disk_snapshot_policy[count.index].name
  zone  = google_compute_instance.vm_instance[count.index].zone
  disk  = google_compute_instance.vm_instance[count.index].name
}
