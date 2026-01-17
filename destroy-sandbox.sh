#!/bin/bash
# ================================================================ #
# Script: destroy-sandbox.sh
# Descrição: Cleanup total da Infra Sandbox para evitar custos
# Autor: Claudio San Roman Rangel
# ================================================================= #

# Variável deve ser idêntica à do script de deploy para funcionar
RG_NAME="rg-sandbox-claudio"
RG_WATCHER="NetworkWatcherRG"

echo "### Iniciando destruição do ambiente: $RG_NAME ###"

# Validação: Verifica se o grupo existe antes de tentar deletar
if az group exists --name $RG_NAME; then
    echo "--> Removendo todos os recursos vinculados... (Aguarde)"

    # --yes: pula a confirmação interativa
    # --no-wait: libera seu terminal enquanto a Azure deleta no background
    az group delete --name $RG_NAME --yes --no-wait
    az group delete --name $RG_WATCHER --yes --no-wait

    echo "### Sucesso: O comando de deleção foi aceito pela Azure. ###"
    echo "### Os recursos serão removidos nos próximos minutos. ###"
else
    echo "### O Resource Group $RG_NAME não existe. Nada para limpar. ###"
fi
