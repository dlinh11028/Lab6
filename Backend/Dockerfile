FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS base
WORKDIR /app
EXPOSE 80

FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build
WORKDIR /src
COPY ["RoleBasedAuth.Api/RoleBasedAuth.Api.csproj", "RoleBasedAuth.Api/"]
COPY ["RoleBasedAuth.Application/RoleBasedAuth.Application.csproj", "RoleBasedAuth.Application/"]
COPY ["RoleBasedAuth.Domain/RoleBasedAuth.Domain.csproj", "RoleBasedAuth.Domain/"]
COPY ["RoleBasedAuth.Infrastructure/RoleBasedAuth.Infrastructure.csproj", "RoleBasedAuth.Infrastructure/"]
RUN dotnet restore "RoleBasedAuth.Api/RoleBasedAuth.Api.csproj"
COPY . .
WORKDIR "/src/RoleBasedAuth.Api"
RUN dotnet build "RoleBasedAuth.Api.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "RoleBasedAuth.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "RoleBasedAuth.Api.dll"]
