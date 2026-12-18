#############################
# Autenticação
#############################
variable "tenancy_ocid" {
  description = "OCID da tenancy."
  type        = string
}

variable "user_ocid" {
  description = "OCID do usuário da API key (null para usar o perfil do ~/.oci/config)."
  type        = string
  default     = null
}

variable "fingerprint" {
  description = "Fingerprint da API key."
  type        = string
  default     = null
}

variable "private_key_path" {
  description = "Caminho local da chave privada da API key. Nunca versione a chave."
  type        = string
  default     = null
}

variable "config_file_profile" {
  description = "Perfil do ~/.oci/config a usar quando user_ocid/fingerprint/private_key_path forem null."
  type        = string
  default     = null
}

variable "region" {
  description = "Região OCI. Ex.: sa-saopaulo-1, us-ashburn-1."
  type        = string
  default     = "sa-saopaulo-1"
}

#############################
# Recursos
#############################
variable "compartment_id" {
  description = "OCID do compartment onde os recursos serão criados."
  type        = string
}

variable "subnet_id" {
  description = "OCID da subnet (preferencialmente privada) onde as instâncias do pool serão criadas."
  type        = string
}

variable "nsg_ids" {
  description = "OCIDs de Network Security Groups aplicados às VNICs das instâncias."
  type        = list(string)
  default     = []
}

variable "availability_domain_index" {
  description = "Índice do Availability Domain da região (0 = AD-1). Obtido dinamicamente, evita AD de outra região."
  type        = number
  default     = 0
}

variable "image_id" {
  description = "OCID da imagem (Oracle Linux 8/9 recomendada; o cloud-init usa dnf e firewalld)."
  type        = string
}

variable "shape" {
  description = "Shape das instâncias."
  type        = string
  default     = "VM.Standard.E4.Flex"
}

variable "ocpus" {
  description = "OCPUs por instância (shapes Flex)."
  type        = number
  default     = 1
}

variable "memory_in_gbs" {
  description = "Memória (GB) por instância (shapes Flex)."
  type        = number
  default     = 8
}

variable "ssh_public_key" {
  description = "Chave pública SSH para o usuário opc (null = sem acesso SSH; use o Bastion Service)."
  type        = string
  default     = null
}

variable "pool_size" {
  description = "Tamanho inicial, mínimo e máximo do pool."
  type = object({
    initial = number
    min     = number
    max     = number
  })
  default = {
    initial = 1
    min     = 1
    max     = 5
  }

  validation {
    condition     = var.pool_size.min <= var.pool_size.initial && var.pool_size.initial <= var.pool_size.max
    error_message = "É preciso que min <= initial <= max."
  }
}

variable "scale_out_cpu_threshold" {
  description = "CPU (%) acima da qual uma instância é adicionada."
  type        = number
  default     = 70
}

variable "scale_in_cpu_threshold" {
  description = "CPU (%) abaixo da qual uma instância é removida."
  type        = number
  default     = 30
}

variable "freeform_tags" {
  description = "Tags aplicadas aos recursos."
  type        = map(string)
  default = {
    environment = "dev"
    managed_by  = "terraform"
  }
}
