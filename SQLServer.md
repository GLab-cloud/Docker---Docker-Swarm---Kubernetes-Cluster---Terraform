# MS SQL Server 2017
-image: mcr.microsoft.com/mssql/server:2017-latest
- user admin: 'sa'
- port: 1433
- databases: '/var/opt/mssql'
- `-e SA_PASSWORD=Password123`
- `-e ACCEPT_EULA=Y`
# SQLCMD
- sqlcmd: (/opt/mssql-tools/bin/sqlcmd)
- `sqlcmd -S host -U user -P password`
