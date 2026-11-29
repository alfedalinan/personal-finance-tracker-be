# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy solution and project files
COPY ["PersonalFinanceTracker.slnx", "./"]
COPY ["PersonalFinanceTracker/PersonalFinanceTracker.csproj", "PersonalFinanceTracker/"]
COPY ["PersonalFinanceTracker.Tests/PersonalFinanceTracker.Tests.csproj", "PersonalFinanceTracker.Tests/"]

# Restore dependencies
RUN dotnet restore "PersonalFinanceTracker/PersonalFinanceTracker.csproj"

# Copy remaining source code
COPY . .

# Publish application in Release mode
WORKDIR "/src/PersonalFinanceTracker"
RUN dotnet publish "PersonalFinanceTracker.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app

# Ensure data directory exists for SQLite persistent volume mount
RUN mkdir -p /app/data

# Copy published artifacts from build stage
COPY --from=build /app/publish .

EXPOSE 8080

ENV ASPNETCORE_URLS=http://+:8080
ENV ConnectionStrings__DefaultConnection="Data Source=/app/data/financetracker.db"

ENTRYPOINT ["dotnet", "PersonalFinanceTracker.dll"]
