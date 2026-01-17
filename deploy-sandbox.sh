#!/bin/bash
# ================================================================ #
# Script: deploy-sandbox.sh
# Descrição: Provisionamento de Infra Sandbox Efêmera via Azure CLI
# Autor: Claudio San Roman Rangel
# ================================================================= #

set -e  # Interrompe o script em caso de erro

# --- Variáveis de Ambiente ---
RG_NAME="rg-sandbox-claudio"
LOCATION="eastus2"
VNET_NAME="vnet-sandbox"
SUBNET_NAME="snet-backend"
NSG_NAME="nsg-sandbox"
VM_NAME="vm-worker-01"
VM_SIZE="Standard_B1s"
ADMIN_USER="claudioadmin"
TAGS="Project=Sandbox Owner=Claudio Environment=Dev"

echo "### Iniciando deploy da infraestrutura ###"

# [VALIDAÇÃO] Verificar se o usuário está logado
if ! az account show > /dev/null 2>&1; then
    echo "Erro: Você não está logado na Azure CLI. Por favor, execute 'az login'."
    exit 1
fi

# 1. Criar Resource Group
echo "--> Criando Resource Group: $RG_NAME..."
az group create --name $RG_NAME --location $LOCATION --tags $TAGS

# 2. Criar NSG (Network Security Group) - Segurança em primeiro lugar
echo "--> Criando NSG: $NSG_NAME..."
az network nsg create --resource-group $RG_NAME --name $NSG_NAME --location $LOCATION

# 3. Criar regra de SSH no NSG
echo "--> Configurando regra de SSH (Porta 22)..."
az network nsg rule create \
    --resource-group $RG_NAME \
    --nsg-name $NSG_NAME \
    --name AllowSSH \
    --priority 1000 \
    --destination-port-ranges 22 \
    --access Allow \
    --protocol Tcp \
    --direction Inbound

# 4. Criar VNet e Subnet associada ao NSG
echo "--> Criando VNet: $VNET_NAME..."
az network vnet create \
    --resource-group $RG_NAME \
    --name $VNET_NAME \
    --address-prefix 10.0.0.0/16 \
    --subnet-name $SUBNET_NAME \
    --subnet-prefix 10.0.1.0/24 \
    --network-security-group $NSG_NAME

# 5. Criar VM (Usando chaves SSH e IP Standard)
echo "--> Provisionando VM: $VM_NAME (isso levará alguns minutos)..."
az vm create \
    --resource-group $RG_NAME \
    --name $VM_NAME \
    --image Ubuntu2204 \
    --size $VM_SIZE \
    --admin-username $ADMIN_USER \
    --vnet-name $VNET_NAME \
    --subnet $SUBNET_NAME \
    --nsg $NSG_NAME \
    --public-ip-sku Standard \
    --generate-ssh-keys

echo "### Deploy concluído com sucesso! ###"
# Capturar o IP Público para facilitar o acesso
IP_PUBLICO=$(az vm show -d -g $RG_NAME -n $VM_NAME --query publicIps -o tsv)
echo "--> Para acessar sua VM, use: ssh $ADMIN_USER@$IP_PUBLICO"
