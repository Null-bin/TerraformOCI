# TerraformOCI: Autoscaling por CPU na Oracle Cloud

[![terraform-ci](https://github.com/Null-bin/TerraformOCI/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/Null-bin/TerraformOCI/actions/workflows/terraform-ci.yml)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)

Cria um **Instance Pool** na OCI com **autoscaling por CPU** (scale-out acima de 70%, scale-in abaixo de 30%) e pós-configuração via **cloud-init** (nginx e atualizações automáticas).

## O que é criado

| Recurso | Detalhe |
|---|---|
| Instance Configuration | Shape Flex (`VM.Standard.E4.Flex`, 1 OCPU / 8 GB), **sem IP público**, **IMDSv1 desabilitado**, criptografia em trânsito do boot volume |
| Instance Pool | Na subnet informada; Availability Domain obtido dinamicamente da região |
| Autoscaling | Política *threshold*: +1 instância com CPU > 70%, −1 com CPU < 30%, entre 1 e 5 instâncias |
| cloud-init | Instala e habilita o nginx, abre HTTP no firewalld e ativa `dnf-automatic` |

## O que foi corrigido

- `variables.tf` estava **vazio**, então `terraform validate` falhava com 5 variáveis não declaradas.
- O autoscaling apontava para a *instance configuration*. O OCI exige um **instance pool**; os atributos (`resource_id`/`resource_type`) e as regras (`policy_type`, `action`, `metric`) também estavam incorretos.
- O Availability Domain fixo `PHX-AD-1` (Phoenix) estava configurado para a região `us-ashburn-1`. Agora ele é lido da própria região.
- O shape Flex não tinha `shape_config`.
- `terraform.tfvars` estava versionado. Agora existe só o `terraform.tfvars.example`, e `*.tfvars` está no `.gitignore`.
- Os scripts `puppet/` (Linux) e `powershell/` (Windows) eram de sistemas diferentes e não eram chamados por nada. Foram substituídos por `cloud-init.yaml`.

## Como usar

```bash
cp terraform.tfvars.example terraform.tfvars   # preencha OCIDs, subnet e imagem
terraform init
terraform plan
terraform apply
```

Para autenticar via `~/.oci/config` em vez de API key nas variáveis, deixe `user_ocid`, `fingerprint` e `private_key_path` vazios e defina `config_file_profile`.

> A subnet deve ser **privada**. Para expor o nginx, coloque um Load Balancer na frente do pool e restrinja o tráfego com NSG (`nsg_ids`). Para acesso administrativo, prefira o **OCI Bastion Service** a SSH direto.

## CI/CD

Cada push e PR executa `terraform fmt`, `validate` e **Checkov**, com os resultados publicados no GitHub Code Scanning (SARIF). O Dependabot atualiza providers e actions.

## Licença

[MIT](LICENSE)
