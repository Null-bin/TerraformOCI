terraform {
  required_version = ">= 1.5.0"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 9.16"
    }
  }
}

# Autenticação via API key. Alternativa: deixe tenancy/user/fingerprint/key
# vazios e use o perfil do ~/.oci/config (config_file_profile).
provider "oci" {
  tenancy_ocid        = var.tenancy_ocid
  user_ocid           = var.user_ocid
  fingerprint         = var.fingerprint
  private_key_path    = var.private_key_path
  region              = var.region
  config_file_profile = var.config_file_profile
}
