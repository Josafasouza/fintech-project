#!/bin/bash

# --- Script de Automação de Infraestrutura no Azure (Versão Final Corrigida) ---

# Configuração de Variáveis
# Usamos um nome fixo e alfanumérico para ser idempotente e compatível com todos os recursos, incluindo o ACR.
PROJECT_NAME="fintechappprod" 

# Localização final que é compatível com todos os recursos para a sua assinatura.
LOCATION="centralus" 

# O nome do grupo de recursos é derivado do nome do projeto fixo.
RESOURCE_GROUP="$PROJECT_NAME-rg"

echo "Iniciando o deploy da infraestrutura para o projeto: $PROJECT_NAME"
echo "Grupo de Recursos: $RESOURCE_GROUP"
echo "Localização: $LOCATION"

# 1. Login no Azure (será interativo, abrindo o navegador)
echo "Efetuando login no Azure..."
az login

# 2. Criação do Grupo de Recursos na localização especificada
# Se o grupo já existir, este comando não fará nada, apenas confirmará que ele existe.
echo "Criando o Grupo de Recursos..."
az group create --name $RESOURCE_GROUP --location $LOCATION

# 3. Deploy do Template Bicep
# Este comando lê o arquivo main.bicep, cria ou atualiza todos os recursos e retorna as saídas (URLs).
echo "Iniciando o deploy dos recursos com Bicep... Isso pode levar vários minutos."
az deployment group create \
  --resource-group $RESOURCE_GROUP \
  --template-file main.bicep \
  --parameters projectName=$PROJECT_NAME \
  --query "properties.outputs" # Filtra a saída para mostrar apenas os outputs do Bicep

echo "Deploy da infraestrutura concluído com sucesso!"