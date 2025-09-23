# Script PowerShell para customizações em Windows pós-provisionamento
Write-Host "Iniciando pós-configuração..."
# Exemplo: ativar firewall rule
New-NetFirewallRule -DisplayName "Allow HTTP" -Direction Inbound -Protocol TCP -LocalPort 80 -Action Allow
Write-Host "Configuração finalizada."
