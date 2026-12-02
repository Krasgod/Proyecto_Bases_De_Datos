
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
import psycopg

from api.database import get_connection


# Inicializar la aplicación
app = FastAPI(
    title="Olist E-Commerce API",
    description="API REST para consultar y administrar la base de datos normalizada de Olist.",
    version="1.0.0"
)


# Modelos de datos
class CustomerCreate(BaseModel):
    customer_id: str = Field(min_length=1)
    customer_unique_id: str = Field(min_length=1)
    customer_zip_code_prefix: str = Field(min_length=1)
    customer_city: str = Field(min_length=1)
    customer_state: str = Field(min_length=2, max_length=2)


class CustomerUpdate(BaseModel):
    customer_unique_id: str = Field(min_length=1)
    customer_zip_code_prefix: str = Field(min_length=1)
    customer_city: str = Field(min_length=1)
    customer_state: str = Field(min_length=2, max_length=2)


# Rutas generales
@app.get("/")
def inicio():
    return {
        "mensaje": "Bienvenido a la API de Olist",
        "estado": "activo"
    }


@app.get("/health")
def verificar_estado():
    return {"status": "ok"}


@app.get("/health/database")
def verificar_base_datos():
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT current_database();")
                database = cur.fetchone()[0]

        return {
            "status": "connected",
            "database": database
        }

    except psycopg.Error:
        raise HTTPException(
            status_code=503,
            detail="No fue posible conectar con la base de datos"
        )


# Consultar todos los clientes
@app.get("/customers")
def obtener_clientes(limit: int = 20, offset: int = 0):

    if limit < 1 or limit > 100:
        raise HTTPException(
            status_code=400,
            detail="El límite debe estar entre 1 y 100"
        )

    if offset < 0:
        raise HTTPException(
            status_code=400,
            detail="El offset no puede ser negativo"
        )

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT
                        customer_id,
                        customer_unique_id,
                        customer_zip_code_prefix,
                        customer_city,
                        customer_state
                    FROM olist.customers
                    ORDER BY customer_id
                    LIMIT %s OFFSET %s;
                """, (limit, offset))

                rows = cur.fetchall()

        columns = [
            "customer_id",
            "customer_unique_id",
            "customer_zip_code_prefix",
            "customer_city",
            "customer_state"
        ]

        return [
            dict(zip(columns, row))
            for row in rows
        ]

    except psycopg.Error:
        raise HTTPException(
            status_code=503,
            detail="Error al consultar los clientes"
        )


# Consultar un cliente por ID
@app.get("/customers/{customer_id}")
def obtener_cliente(customer_id: str):

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT
                        customer_id,
                        customer_unique_id,
                        customer_zip_code_prefix,
                        customer_city,
                        customer_state
                    FROM olist.customers
                    WHERE customer_id = %s;
                """, (customer_id,))

                row = cur.fetchone()

        if row is None:
            raise HTTPException(
                status_code=404,
                detail="Cliente no encontrado"
            )

        columns = [
            "customer_id",
            "customer_unique_id",
            "customer_zip_code_prefix",
            "customer_city",
            "customer_state"
        ]

        return dict(zip(columns, row))

    except psycopg.Error:
        raise HTTPException(
            status_code=503,
            detail="Error al consultar el cliente"
        )


# Crear un cliente
@app.post("/customers", status_code=201)
def crear_cliente(customer: CustomerCreate):

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:

                # Crear el perfil si todavía no existe
                cur.execute("""
                    INSERT INTO olist.customer_profiles (
                        customer_unique_id
                    )
                    VALUES (%s)
                    ON CONFLICT (customer_unique_id) DO NOTHING;
                """, (customer.customer_unique_id,))

                # Crear el cliente
                cur.execute("""
                    INSERT INTO olist.customers (
                        customer_id,
                        customer_unique_id,
                        customer_zip_code_prefix,
                        customer_city,
                        customer_state
                    )
                    VALUES (%s, %s, %s, %s, %s)
                    RETURNING customer_id;
                """, (
                    customer.customer_id,
                    customer.customer_unique_id,
                    customer.customer_zip_code_prefix,
                    customer.customer_city,
                    customer.customer_state
                ))

                nuevo_id = cur.fetchone()[0]

        return {
            "mensaje": "Cliente creado correctamente",
            "customer_id": nuevo_id
        }

    except psycopg.errors.UniqueViolation:
        raise HTTPException(
            status_code=409,
            detail="El identificador del cliente ya existe"
        )

    except psycopg.IntegrityError:
        raise HTTPException(
            status_code=409,
            detail="No se pudo crear el cliente por una restricción de integridad"
        )

    except psycopg.Error:
        raise HTTPException(
            status_code=503,
            detail="Error al crear el cliente"
        )


# Actualizar un cliente
@app.put("/customers/{customer_id}")
def actualizar_cliente(
    customer_id: str,
    customer: CustomerUpdate
):

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    UPDATE olist.customers
                    SET
                        customer_unique_id = %s,
                        customer_zip_code_prefix = %s,
                        customer_city = %s,
                        customer_state = %s
                    WHERE customer_id = %s
                    RETURNING customer_id;
                """, (
                    customer.customer_unique_id,
                    customer.customer_zip_code_prefix,
                    customer.customer_city,
                    customer.customer_state,
                    customer_id
                ))

                resultado = cur.fetchone()

        if resultado is None:
            raise HTTPException(
                status_code=404,
                detail="Cliente no encontrado"
            )

        return {
            "mensaje": "Cliente actualizado correctamente",
            "customer_id": resultado[0]
        }

    except HTTPException:
        raise

    except psycopg.IntegrityError:
        raise HTTPException(
            status_code=409,
            detail="La actualización viola una restricción de integridad"
        )

    except psycopg.Error:
        raise HTTPException(
            status_code=503,
            detail="Error al actualizar el cliente"
        )


# Eliminar un cliente
@app.delete("/customers/{customer_id}")
def eliminar_cliente(customer_id: str):

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:

                cur.execute("""
                    DELETE FROM olist.customers
                    WHERE customer_id = %s
                    RETURNING customer_id, customer_unique_id;
                """, (customer_id,))

                resultado = cur.fetchone()

                if resultado is None:
                    raise HTTPException(
                        status_code=404,
                        detail="Cliente no encontrado"
                    )

                eliminado_id = resultado[0]
                perfil_id = resultado[1]

                # Eliminar el perfil solamente si ya no tiene clientes asociados
                cur.execute("""
                    DELETE FROM olist.customer_profiles
                    WHERE customer_unique_id = %s
                    AND NOT EXISTS (
                        SELECT 1
                        FROM olist.customers
                        WHERE customer_unique_id = %s
                    );
                """, (perfil_id, perfil_id))

        return {
            "mensaje": "Cliente eliminado correctamente",
            "customer_id": eliminado_id
        }

    except HTTPException:
        raise

    except psycopg.IntegrityError:
        raise HTTPException(
            status_code=409,
            detail="No se puede eliminar el cliente porque tiene registros relacionados"
        )

    except psycopg.Error:
        raise HTTPException(
            status_code=503,
            detail="Error al eliminar el cliente"
        )
