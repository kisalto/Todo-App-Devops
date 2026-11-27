#!/usr/bin/env bash
# Gera inventory/hosts.ini a partir dos outputs do Terraform.
# Uso (na raiz do repo): ./ansible/gerar-inventario.sh [caminho-da-chave]
set -euo pipefail
KEY="${1:-~/.ssh/todoapp-key.pem}"
TF="terraform -chdir=terraform"
DIR="$(cd "$(dirname "$0")" && pwd)"

cat > "$DIR/inventory/hosts.ini" <<INV
[app]
vm-app ansible_host=$($TF output -raw app_public_ip)

[db]
vm-db ansible_host=$($TF output -raw db_public_ip) private_ip=$($TF output -raw db_private_ip)

[all:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=$KEY
INV

echo "Inventário gerado em $DIR/inventory/hosts.ini"
echo "backup_bucket=$($TF output -raw backup_bucket)"
