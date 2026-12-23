var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();
builder.WebHost.UseUrls("http://0.0.0.0:8085");
app.MapGet("/", async context => {
    Console.WriteLine(System.Net.Dns.GetHostName());
    Task.Delay(1000).Wait();
    await context.Response.WriteAsync("DotNet App on Swarm, host="+System.Net.Dns.GetHostName());
});

app.Run();
