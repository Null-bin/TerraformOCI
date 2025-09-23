# OCI Autoscaling + Puppet (Linux/Windows)

1. Copie `env/terraform.tfvars.example` para `terraform.tfvars` e preencha.
2. Ajuste `env/provider.tf` com seu backend (opcional) e provider OCI.
3. `terraform init && terraform plan && terraform apply`.

### O que provisiona
- (Opcional) VCN + Subnet pública simples
- Instance Configuration (Linux **ou** Windows)
  - Linux: cloud-init instala Puppet Agent e executa `puppet agent -t`
  - Windows: cloudbase-init roda PowerShell, instala Puppet, executa `windows_finalize_ps1` se fornecido
- Instance Pool
- Auto Scaling (threshold por CPU) – scale-out/in +/- 1 instância

### Observações
- O primeiro `puppet agent -t` pode falhar se a CA aguarda assinatura; o serviço fica habilitado e re-tenta.
- Ajuste ADs/placement conforme necessidade multi-AD.
- Para rede corporativa, defina `create_network=false` e passe `subnet_ocid` existente.


### Dicas de produção

Políticas/IAM: garanta que o compartimento permita ao serviço de Autoscaling operar no Instance Pool e que sua identidade (user/dynamic group) tenha manage instance-pools, use instances, read metrics, etc., no compartment.

Imagens: pegue o OCID da imagem desejada (Oracle Linux 8/9 ou Windows Server) em sa-saopaulo-1 para velocidade.

Puppet: se usa Puppet Server/CA com autosigning condicional, adicione regra por FQDN/IP do pool; senão, aprove o CSR no primeiro ciclo.

Windows: o user_data chega ao cloudbase-init; o script acima já força TLS1.2 e faz silent install do Puppet.

Observabilidade: ative o Compute Agent/OS Management para métricas; o Auto Scaling usa CPU média do pool.

Hardening: adicione ao windows-finalize.ps1.tftpl e ao shell Linux (iptables, CIS Benchmarks, etc.) conforme sua política.
