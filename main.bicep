// main.bicep

// =================================================================================
// PARÂMETROS DE ENTRADA
// =================================================================================

@description('O nome base para todos os recursos. Deve ser único globalmente.')
param projectName string

@description('A localização para criar os recursos.')
param location string = resourceGroup().location


// =================================================================================
// RECURSOS DA PLATAFORMA (AMBIENTE, BANCO DE DADOS, SEGREDOS)
// =================================================================================

@description('Ambiente gerenciado para os Container Apps.')
resource containerAppEnvironment 'Microsoft.App/managedEnvironments@2023-05-01' = {
  name: '${projectName}-env'
  location: location
  properties: {} // Correção para o schema do ambiente
}

@description('Servidor PostgreSQL Flexível.')
resource postgresServer 'Microsoft.DBforPostgreSQL/flexibleServers@2023-03-01-preview' = {
  name: '${projectName}-pgserver'
  location: location
  sku: {
    name: 'Standard_B1ms'
    tier: 'Burstable'
  }
  properties: {
    administratorLogin: 'pgadmin'
    // ATENÇÃO: Em um projeto real, use o Key Vault ou um parâmetro seguro para a senha.
    administratorLoginPassword: 'Password1234!' 
    version: '15'
    storage: {
      storageSizeGB: 32
    }
  }
}

@description('Banco de dados dentro do servidor PostgreSQL.')
resource postgresDb 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2023-03-01-preview' = {
  parent: postgresServer
  name: '${projectName}-db'
}

@description('Azure Key Vault para armazenar segredos.')
resource keyVault 'Microsoft.KeyVault/vaults@2023-02-01' = {
  name: '${projectName}-kv'
  location: location
  properties: {
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: subscription().tenantId
    accessPolicies: [] // As permissões serão dadas via Managed Identity
  }
}


// =================================================================================
// RECURSOS DA APLICAÇÃO (BACK-END E FRONT-END)
// =================================================================================

@description('Azure Container Registry para armazenar as imagens Docker.')
resource containerRegistry 'Microsoft.ContainerRegistry/registries@2023-01-01-preview' = {
  name: projectName // ACR precisa de um nome globalmente único, usamos o projectName
  location: location
  sku: {
    name: 'Basic'
  }
  properties: {
    adminUserEnabled: true
  }
}

@description('A API .NET rodando como um Container App.')
resource apiApp 'Microsoft.App/containerApps@2023-05-01' = {
  name: '${projectName}-api'
  location: location
  properties: {
    managedEnvironmentId: containerAppEnvironment.id
    configuration: {
      ingress: {
        external: true // Permite acesso externo à API
        targetPort: 8080 // A porta que a API expõe dentro do contêiner (ajuste se necessário)
      }
      // O bloco 'secrets' foi removido para resolver o erro de dependência.
    }
    template: {
      containers: [
        {
          name: 'fintech-api-container'
          // A imagem será atualizada pelo pipeline de CI/CD. Usamos uma de exemplo para o deploy inicial.
          image: 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'
          // O bloco 'env' foi removido. A connection string será injetada no pipeline de CI/CD.
        }
      ]
    }
  }
  // Cria uma identidade gerenciada para este app, para que ele possa acessar o Key Vault sem senhas
  identity: {
    type: 'SystemAssigned'
  }
}

@description('O App React como um Azure Static Web App.')
resource frontendApp 'Microsoft.Web/staticSites@2022-09-01' = {
  name: '${projectName}-app'
  location: location
  sku: {
    name: 'Free'
    tier: 'Free'
  }
  properties: {
    // A configuração do repositório é feita no primeiro deploy via CI/CD
  }
}


// =================================================================================
// SAÍDAS (OUTPUTS)
// =================================================================================

@description('URL do front-end da aplicação.')
output frontendUrl string = 'https://${frontendApp.properties.defaultHostname}'

@description('URL da API do back-end.')
output apiUrl string = 'https://${apiApp.properties.configuration.ingress.fqdn}'