var builder = WebApplication.CreateBuilder(args);

// Adiciona serviços ao contêiner.
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
// Adiciona o pacote do Swagger que instalamos
builder.Services.AddSwaggerGen(); 

var app = builder.Build();

// Configura o pipeline de requisições HTTP.
// O 'if' garante que o Swagger só estará disponível em ambiente de desenvolvimento.
// Para nosso teste no Docker, ele funcionará.
if (app.Environment.IsDevelopment() || app.Environment.IsProduction()) // Ajuste para funcionar no Docker
{
    app.UseSwagger();
    // A linha abaixo garante que a UI do Swagger esteja disponível
    // na raiz do site (ex: localhost:8080/swagger)
    app.UseSwaggerUI(options =>
    {
        options.SwaggerEndpoint("/swagger/v1/swagger.json", "v1");
        options.RoutePrefix = "swagger"; 
    });
}

// app.UseHttpsRedirection(); // Comentado para funcionar no Docker

app.UseAuthorization();

app.MapControllers();

app.Run();