# SuperStock SV

API REST para el inventario y las ventas de un supermercado, con datos en un clúster de Cassandra de dos nodos.

Es un proyecto académico de Base de Datos II en la UEES. La primera versión usaba MongoDB y esta se migró a Cassandra.

## Qué incluye

- Productos, con búsqueda por código de barras.
- Proveedores.
- Ventas que revisan existencias y descuentan inventario. Al anular una venta, el inventario se repone.
- Reportes de ventas por día, ventas por categoría y productos con pocas existencias.
- Inicio de sesión con JWT y contraseñas cifradas con BCrypt.
- Scripts para respaldar y restaurar los dos nodos con `nodetool`.

## Permisos

| Acción | Roles |
| --- | --- |
| Consultar productos, proveedores y ventas | Cualquier usuario con sesión |
| Crear y editar productos | admin, bodeguero |
| Crear y editar proveedores | admin, gerente |
| Registrar ventas | admin, cajero |
| Anular ventas y ver reportes | admin, gerente |
| Eliminar registros y crear usuarios | admin |

## Tecnologías

- .NET 10 y ASP.NET Core Web API
- Apache Cassandra
- JWT, BCrypt y Swagger
- Docker Compose

El código está separado en cuatro capas: Domain, Application, Infrastructure y API.

## Cómo ejecutarlo

Requiere Docker.

```bash
git clone https://github.com/EdgardoJordan27/SuperStock_SV_v2.git
cd SuperStock_SV_v2/SuperStockAPI_V2-feature-backup-nodetool
```

Crear en esa carpeta un archivo `.env` con una clave propia de al menos 32 caracteres. Se usa para firmar los tokens y no se sube al repositorio:

```
JWTKey=una-clave-propia-de-al-menos-32-caracteres
```

Después, levantar todo:

```bash
docker compose up --build
```

El primer arranque tarda unos minutos, mientras se levantan los dos nodos. Después, abrir `http://localhost:8080/swagger`.

Al iniciar se crean las tablas y un administrador de demostración, definido en `SuperStock.API/Program.cs`. Es solo para uso local.

## Limitaciones

Registrar la venta y descontar el inventario son operaciones separadas. Dos ventas simultáneas del mismo producto podrían dejar mal las existencias.
