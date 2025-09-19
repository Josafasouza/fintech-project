# Estágio 1: Build da Aplicação
# Usamos a imagem do SDK que é maior, mas contém todas as ferramentas de compilação.
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build-env
WORKDIR /app

# Copia os arquivos .csproj e a solution primeiro. Isso otimiza o cache do Docker,
# fazendo com que o 'dotnet restore' só seja executado novamente se os projetos mudarem.
COPY *.sln .
COPY src/Presentation/MyApi.Api/*.csproj ./src/Presentation/MyApi.Api/
# Descomente e adicione os COPYs para os outros projetos da sua arquitetura quando você criá-los:
# COPY src/Core/MyApi.Domain/*.csproj ./src/Core/MyApi.Domain/
# COPY src/Core/MyApi.Application/*.csproj ./src/Core/MyApi.Application/
# COPY src/Infrastructure/*.csproj ./src/Infrastructure/
RUN dotnet restore

# Agora, copia todo o resto do código-fonte.
COPY . .

# Publica a aplicação, criando os arquivos otimizados para execução.
RUN dotnet publish -c Release -o out src/Presentation/MyApi.Api

# Estágio 2: Imagem Final de Execução
# Usamos a imagem aspnet que é muito mais leve, pois não contém as ferramentas de compilação.
FROM mcr.microsoft.com/dotnet/aspnet:9.0
WORKDIR /app
COPY --from=build-env /app/out .

# ==============================================================================
# A CORREÇÃO PRINCIPAL ESTÁ AQUI:
# Esta linha força a aplicação .NET a escutar na porta 8080, que é a mesma
# porta que o Azure Container Apps está tentando acessar (targetPort).
ENV ASPNETCORE_URLS=http://+:8080
# ==============================================================================

# Expõe a porta 8080 para o mundo exterior (boa prática).
EXPOSE 8080

# Define o comando para iniciar a aplicação quando o contêiner rodar.
ENTRYPOINT ["dotnet", "MyApi.Api.dll"]