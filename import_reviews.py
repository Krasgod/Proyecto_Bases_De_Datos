
import pandas as pd
import psycopg

# Leer el archivo original
df = pd.read_csv(
    "data/original/olist_order_reviews_dataset.csv"
)

# Conectar con PostgreSQL
conn = psycopg.connect(
    host="localhost",
    port=5433,
    dbname="olist_db",
    user="postgres",
    password=input("Contraseña de PostgreSQL: ")
)

try:
    with conn.cursor() as cur:
        # Insertar los registros
        with cur.copy("""
            COPY raw.order_reviews (
                review_id,
                order_id,
                review_score,
                review_comment_title,
                review_comment_message,
                review_creation_date,
                review_answer_timestamp
            )
            FROM STDIN
        """) as copy:
            for row in df.itertuples(index=False, name=None):
                copy.write_row(tuple(
                    None if pd.isna(value) else str(value)
                    for value in row
))
                

    conn.commit()
    print(f"Importación exitosa: {len(df)} registros.")

except Exception:
    conn.rollback()
    raise

finally:
    conn.close()
