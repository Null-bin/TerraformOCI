provider "oci" {
  tenancy_ocid        = var.tenancy_ocid
  user_ocid           = var.user_ocid
  fingerprint         = var.fingerprint
  private_key_path    = var.private_key_path
  region              = var.region
}

resource "oci_core_instance_configuration" "autoscale_config" {
  compartment_id = var.compartment_id

  instance_details {
    instance_type = "compute"
    launch_details {
      compartment_id = var.compartment_id
      availability_domain = var.availability_domain
      shape = var.shape
      source_details {
        source_type = "image"
        image_id    = var.image_id
      }
    }
  }
}

resource "oci_autoscaling_auto_scaling_configuration" "autoscale" {
  compartment_id = var.compartment_id
  display_name   = "AutoScalingGroup"
  cool_down_in_seconds = 300
  auto_scaling_resources {
    resource_id   = oci_core_instance_configuration.autoscale_config.id
    resource_type = "instanceConfiguration"
  }
  policies {
    display_name = "ScaleOutPolicy"
    capacity {
      initial = 1
      min     = 1
      max     = 5
    }
    rules {
      metric_type = "CPU_UTILIZATION"
      threshold {
        operator = "GT"
        value    = 70
      }
    }
  }
}
