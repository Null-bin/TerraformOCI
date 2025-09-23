output "instance_config_id" {
  value = oci_core_instance_configuration.autoscale_config.id
}

output "autoscaling_config_id" {
  value = oci_autoscaling_auto_scaling_configuration.autoscale.id
}

