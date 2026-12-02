# REST API

This directory contains the REST API developed with Python and FastAPI.

## Planned functionality

The API will provide CRUD operations (Create, Read, Update, Delete) for the normalized Olist database tables.

## Planned files

- `main.py` — Main application entry point.
- `database.py` — PostgreSQL database connection.
- `models.py` — Database models.
- `schemas.py` — Data validation schemas.
- `requirements.txt` — Python dependencies.

The API documentation will be available through FastAPI's Swagger UI.


# API REST - Olist E-Commerce

## 1. Descripción

Se desarrolló una API REST utilizando FastAPI y PostgreSQL para consultar y administrar información del conjunto de datos Olist E-Commerce.

La API opera sobre el esquema normalizado `olist`, implementado como parte del proyecto de bases de datos.

## 2. Tecnologías utilizadas

- Python 3.13
- FastAPI
- PostgreSQL
- Psycopg 3
- Pydantic
- Uvicorn
- python-dotenv

## 3. Configuración e instalación

Desde el directorio raíz del proyecto, crear y activar un entorno virtual:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

Instalar las dependencias:

```powershell
python -m pip install -r requirements.txt
```

Crear un archivo `.env` en el directorio raíz con las siguientes variables:

```env
DB_HOST=localhost
DB_PORT=5433
DB_NAME=olist_db
DB_USER=postgres
DB_PASSWORD=TU_CONTRASEÑA
```

Sustituir `TU_CONTRASEÑA` por la contraseña local de PostgreSQL.

## 4. Ejecución

Desde el directorio raíz del proyecto, ejecutar:

```powershell
python -m uvicorn api.main:app --reload
```

La API estará disponible en:

- Aplicación: http://127.0.0.1:8000
- Documentación interactiva: http://127.0.0.1:8000/docs

## 5. Endpoints disponibles

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/` | Información general de la API |
| GET | `/health` | Estado de la aplicación |
| GET | `/health/database` | Estado de la conexión a PostgreSQL |
| GET | `/customers` | Consultar clientes con paginación |
| GET | `/customers/{customer_id}` | Consultar un cliente específico |
| POST | `/customers` | Crear un cliente |
| PUT | `/customers/{customer_id}` | Actualizar un cliente |
| DELETE | `/customers/{customer_id}` | Eliminar un cliente |

## 6. Ejemplos de consumo

### Consultar clientes

```http
GET /customers?limit=20&offset=0
```

### Consultar un cliente

```http
GET /customers/{customer_id}
```

### Crear un cliente

```json
{
  "customer_id": "CUSTOMER_001",
  "customer_unique_id": "UNIQUE_001",
  "customer_zip_code_prefix": "01000",
  "customer_city": "sao paulo",
  "customer_state": "SP"
}
```

### Actualizar un cliente

```json
{
  "customer_unique_id": "UNIQUE_001",
  "customer_zip_code_prefix": "02000",
  "customer_city": "santos",
  "customer_state": "SP"
}
```

### Eliminar un cliente

```http
DELETE /customers/{customer_id}
```

## 7. Manejo de errores HTTP

La API contempla los siguientes códigos de respuesta:

| Código | Significado |
|---|---|
| 200 | Operación realizada correctamente |
| 201 | Recurso creado correctamente |
| 400 | Parámetros de consulta inválidos |
| 404 | Cliente no encontrado |
| 409 | Conflicto con restricciones de integridad |
| 422 | Error de validación de los datos de entrada |
| 503 | Error de conexión o consulta a la base de datos |

## 8. Validaciones y pruebas

Se realizaron pruebas mediante la documentación interactiva de Swagger.

Se verificaron:

- Consultas generales e individuales.
- Creación de clientes.
- Actualización de registros.
- Eliminación de registros.
- Reutilización de perfiles de cliente.
- Validación de parámetros.
- Respuestas ante identificadores inexistentes.
- Integridad referencial entre clientes y perfiles.

Las pruebas de escritura utilizaron registros temporales, posteriormente eliminados para conservar los datos originales.

## 9. Estructura de la API

- `main.py`: definición de modelos, endpoints y manejo de solicitudes HTTP.
- `database.py`: configuración y conexión con PostgreSQL.
- `.env`: variables de configuración y credenciales locales. Este archivo no debe incluirse en el repositorio público.
