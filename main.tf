# Availability Domain obtido da própria região (o valor fixo anterior,
# "PHX-AD-1", não existia em us-ashburn-1).
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

locals {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[var.availability_domain_index].name

  metadata = merge(
    { user_data = base64encode(file("${path.module}/cloud-init.yaml")) },
    var.ssh_public_key == null ? {} : { ssh_authorized_keys = var.ssh_public_key }
  )
}

#############################
# Instance Configuration (template das instâncias)
#############################
resource "oci_core_instance_configuration" "autoscale_config" {
  compartment_id = var.compartment_id
  display_name   = "autoscale-instance-config"
  freeform_tags  = var.freeform_tags

  instance_details {
    instance_type = "compute"

    launch_details {
      compartment_id = var.compartment_id
      shape          = var.shape
      metadata       = local.metadata
      freeform_tags  = var.freeform_tags

      shape_config {
        ocpus         = var.ocpus
        memory_in_gbs = var.memory_in_gbs
      }

      source_details {
        source_type = "image"
        image_id    = var.image_id
      }

      create_vnic_details {
        assign_public_ip = false
        nsg_ids          = var.nsg_ids
      }

      # Bloqueia o endpoint legado IMDSv1 (mitiga SSRF -> roubo de credenciais)
      instance_options {
        are_legacy_imds_endpoints_disabled = true
      }

      # Criptografia em trânsito entre instância e boot volume
      is_pv_encryption_in_transit_enabled = true

      agent_config {
        is_monitoring_disabled = false
        is_management_disabled = false
      }
    }
  }
}

#############################
# Instance Pool (o autoscaling atua sobre o pool, não sobre a configuração)
#############################
resource "oci_core_instance_pool" "pool" {
  compartment_id            = var.compartment_id
  display_name              = "autoscale-pool"
  instance_configuration_id = oci_core_instance_configuration.autoscale_config.id
  size                      = var.pool_size.initial
  freeform_tags             = var.freeform_tags

  placement_configurations {
    availability_domain = local.availability_domain
    primary_subnet_id   = var.subnet_id
  }

  # O tamanho passa a ser controlado pelo autoscaling
  lifecycle {
    ignore_changes = [size]
  }
}

#############################
# Autoscaling por CPU (scale-out e scale-in)
#############################
resource "oci_autoscaling_auto_scaling_configuration" "autoscale" {
  compartment_id       = var.compartment_id
  display_name         = "autoscale-cpu"
  cool_down_in_seconds = 300
  is_enabled           = true
  freeform_tags        = var.freeform_tags

  auto_scaling_resources {
    id   = oci_core_instance_pool.pool.id
    type = "instancePool"
  }

  policies {
    display_name = "cpu-threshold-policy"
    policy_type  = "threshold"

    capacity {
      initial = var.pool_size.initial
      min     = var.pool_size.min
      max     = var.pool_size.max
    }

    rules {
      display_name = "scale-out"
      action {
        type  = "CHANGE_COUNT_BY"
        value = 1
      }
      metric {
        metric_type = "CPU_UTILIZATION"
        threshold {
          operator = "GT"
          value    = var.scale_out_cpu_threshold
        }
      }
    }

    rules {
      display_name = "scale-in"
      action {
        type  = "CHANGE_COUNT_BY"
        value = -1
      }
      metric {
        metric_type = "CPU_UTILIZATION"
        threshold {
          operator = "LT"
          value    = var.scale_in_cpu_threshold
        }
      }
    }
  }
}
