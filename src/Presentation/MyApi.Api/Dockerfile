# Estágio 1: Build
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build-env
WORKDIR /app

# Copia os arquivos .csproj e a solution primeiro para otimizar o cache do Docker
COPY *.sln .
COPY src/Presentation/MyApi.Api/*.csproj ./src/Presentation/MyApi.Api/
# Descomente e adicione os COPYs para os outros projetos quando você criá-los
# COPY src/Core/MyApi.Domain/*.csproj ./src/Core/MyApi.Domain/
# COPY src/Core/MyApi.Application/*.csproj ./src/Core/MyApi.Application/
# COPY src/Infrastructure/*.csproj ./src/Infrastructure/
RUN dotnet restore

# Copia todo o código-fonte restante
COPY . .

# Publica a aplicação, criando os arquivos prontos para execução
RUN dotnet publish -c Release -o out src/Presentation/MyApi.Api

# Estágio 2: Imagem Final (mais leve)
FROM mcr.microsoft.com/dotnet/aspnet:9.0
WORKDIR /app
COPY --from=build-env /app/out .
EXPOSE 8080
ENTRYPOINT ["dotnet", "MyApi.Api.dll"]