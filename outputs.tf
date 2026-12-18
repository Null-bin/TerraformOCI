output "instance_config_id" {
  description = "OCID da Instance Configuration."
  value       = oci_core_instance_configuration.autoscale_config.id
}

output "instance_pool_id" {
  description = "OCID do Instance Pool."
  value       = oci_core_instance_pool.pool.id
}

output "autoscaling_config_id" {
  description = "OCID da configuração de autoscaling."
  value       = oci_autoscaling_auto_scaling_configuration.autoscale.id
}

output "availability_domain" {
  description = "Availability Domain usado pelo pool."
  value       = local.availability_domain
}
