-- =====================================================
-- PROYECTO OLIST
-- 01. DATA PROFILING
-- Objetivo: verificar el volumen de datos por tabla
-- =====================================================

SELECT 'customers' AS tabla, COUNT(*) AS registros
FROM raw.customers

UNION ALL

SELECT 'geolocation', COUNT(*)
FROM raw.geolocation

UNION ALL

SELECT 'order_items', COUNT(*)
FROM raw.order_items

UNION ALL

SELECT 'order_payments', COUNT(*)
FROM raw.order_payments

UNION ALL

SELECT 'order_reviews', COUNT(*)
FROM raw.order_reviews

UNION ALL

SELECT 'orders', COUNT(*)
FROM raw.orders

UNION ALL

SELECT 'products', COUNT(*)
FROM raw.products

UNION ALL

SELECT 'sellers', COUNT(*)
FROM raw.sellers

UNION ALL

SELECT 'category_translation', COUNT(*)
FROM raw.category_translation;



-- ============================================================
-- PROYECTO: OLIST BRAZILIAN E-COMMERCE
-- ARCHIVO: 01_data_profiling.sql
-- ETAPA: EXPLORACIÓN Y DIAGNÓSTICO DE DATOS
--
-- Objetivos:
-- 1. Verificar el volumen de información de cada tabla.
-- 2. Identificar valores nulos.
-- 3. Evaluar preliminarmente la calidad de los datos.
--
-- IMPORTANTE:
-- Todas las tablas pertenecen al esquema raw.
-- Los datos originales se mantienen sin modificaciones.
-- ============================================================


-- ============================================================
-- 1. CONTEO DE REGISTROS POR TABLA
-- ============================================================
-- Objetivo:
-- Conocer el volumen de información de cada tabla
-- y comprobar que las importaciones se realizaron correctamente.

SELECT 'customers' AS tabla, COUNT(*) AS registros
FROM raw.customers

UNION ALL

SELECT 'geolocation', COUNT(*)
FROM raw.geolocation

UNION ALL

SELECT 'order_items', COUNT(*)
FROM raw.order_items

UNION ALL

SELECT 'order_payments', COUNT(*)
FROM raw.order_payments

UNION ALL

SELECT 'order_reviews', COUNT(*)
FROM raw.order_reviews

UNION ALL

SELECT 'orders', COUNT(*)
FROM raw.orders

UNION ALL

SELECT 'products', COUNT(*)
FROM raw.products

UNION ALL

SELECT 'sellers', COUNT(*)
FROM raw.sellers

UNION ALL

SELECT 'category_translation', COUNT(*)
FROM raw.category_translation;


-- ============================================================
-- 2. ANÁLISIS DE VALORES NULOS: CUSTOMERS
-- ============================================================
-- Objetivo:
-- Identificar valores faltantes en los atributos de clientes.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS customer_id_nulos,
    COUNT(*) FILTER (WHERE customer_unique_id IS NULL) AS customer_unique_id_nulos,
    COUNT(*) FILTER (WHERE customer_zip_code_prefix IS NULL) AS zip_code_nulos,
    COUNT(*) FILTER (WHERE customer_city IS NULL) AS city_nulos,
    COUNT(*) FILTER (WHERE customer_state IS NULL) AS state_nulos
FROM raw.customers;


-- ============================================================
-- 3. ANÁLISIS DE VALORES NULOS: ORDERS
-- ============================================================
-- Objetivo:
-- Identificar valores faltantes en los pedidos y sus fechas.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS order_id_nulos,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS customer_id_nulos,
    COUNT(*) FILTER (WHERE order_status IS NULL) AS status_nulos,
    COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS purchase_nulos,
    COUNT(*) FILTER (WHERE order_approved_at IS NULL) AS approved_nulos,
    COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL) AS carrier_nulos,
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS delivered_nulos,
    COUNT(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS estimated_nulos
FROM raw.orders;


-- ============================================================
-- 4. ANÁLISIS DE VALORES NULOS: ORDER_ITEMS
-- ============================================================
-- Objetivo:
-- Revisar la integridad de los artículos asociados a pedidos,
-- incluyendo productos, vendedores, precios y envío.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS order_id_nulos,
    COUNT(*) FILTER (WHERE order_item_id IS NULL) AS item_id_nulos,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS product_id_nulos,
    COUNT(*) FILTER (WHERE seller_id IS NULL) AS seller_id_nulos,
    COUNT(*) FILTER (WHERE shipping_limit_date IS NULL) AS shipping_date_nulos,
    COUNT(*) FILTER (WHERE price IS NULL) AS price_nulos,
    COUNT(*) FILTER (WHERE freight_value IS NULL) AS freight_nulos
FROM raw.order_items;


-- ============================================================
-- 5. ANÁLISIS DE VALORES NULOS: ORDER_PAYMENTS
-- ============================================================
-- Objetivo:
-- Identificar valores faltantes en los registros de pagos.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS order_id_nulos,
    COUNT(*) FILTER (WHERE payment_sequential IS NULL) AS sequential_nulos,
    COUNT(*) FILTER (WHERE payment_type IS NULL) AS type_nulos,
    COUNT(*) FILTER (WHERE payment_installments IS NULL) AS installments_nulos,
    COUNT(*) FILTER (WHERE payment_value IS NULL) AS value_nulos
FROM raw.order_payments;


-- ============================================================
-- 6. ANÁLISIS DE VALORES NULOS: ORDER_REVIEWS
-- ============================================================
-- Objetivo:
-- Revisar la integridad de las reseñas y detectar campos
-- opcionales que no fueron completados por los clientes.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE review_id IS NULL) AS review_id_nulos,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS order_id_nulos,
    COUNT(*) FILTER (WHERE review_score IS NULL) AS score_nulos,
    COUNT(*) FILTER (WHERE review_comment_title IS NULL) AS title_nulos,
    COUNT(*) FILTER (WHERE review_comment_message IS NULL) AS message_nulos,
    COUNT(*) FILTER (WHERE review_creation_date IS NULL) AS creation_date_nulos,
    COUNT(*) FILTER (WHERE review_answer_timestamp IS NULL) AS answer_timestamp_nulos
FROM raw.order_reviews;


-- ============================================================
-- 7. ANÁLISIS DE VALORES NULOS: PRODUCTS
-- ============================================================
-- Objetivo:
-- Identificar valores faltantes en los atributos descriptivos
-- y físicos de los productos.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS product_id_nulos,
    COUNT(*) FILTER (WHERE product_category_name IS NULL) AS category_nulos,
    COUNT(*) FILTER (WHERE product_name_lenght IS NULL) AS name_length_nulos,
    COUNT(*) FILTER (WHERE product_description_lenght IS NULL) AS description_length_nulos,
    COUNT(*) FILTER (WHERE product_photos_qty IS NULL) AS photos_nulos,
    COUNT(*) FILTER (WHERE product_weight_g IS NULL) AS weight_nulos,
    COUNT(*) FILTER (WHERE product_length_cm IS NULL) AS length_nulos,
    COUNT(*) FILTER (WHERE product_height_cm IS NULL) AS height_nulos,
    COUNT(*) FILTER (WHERE product_width_cm IS NULL) AS width_nulos
FROM raw.products;


-- ============================================================
-- 8. ANÁLISIS DE VALORES NULOS: SELLERS
-- ============================================================
-- Objetivo:
-- Revisar la integridad de los atributos de los vendedores.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE seller_id IS NULL) AS seller_id_nulos,
    COUNT(*) FILTER (WHERE seller_zip_code_prefix IS NULL) AS zip_nulos,
    COUNT(*) FILTER (WHERE seller_city IS NULL) AS city_nulos,
    COUNT(*) FILTER (WHERE seller_state IS NULL) AS state_nulos
FROM raw.sellers;


-- ============================================================
-- 9. ANÁLISIS DE VALORES NULOS: GEOLOCATION
-- ============================================================
-- Objetivo:
-- Identificar valores faltantes en los códigos postales,
-- coordenadas geográficas y datos de ubicación.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE geolocation_zip_code_prefix IS NULL) AS zip_nulos,
    COUNT(*) FILTER (WHERE geolocation_lat IS NULL) AS lat_nulos,
    COUNT(*) FILTER (WHERE geolocation_lng IS NULL) AS lng_nulos,
    COUNT(*) FILTER (WHERE geolocation_city IS NULL) AS city_nulos,
    COUNT(*) FILTER (WHERE geolocation_state IS NULL) AS state_nulos
FROM raw.geolocation;


-- ============================================================
-- 10. ANÁLISIS DE VALORES NULOS: CATEGORY_TRANSLATION
-- ============================================================
-- Objetivo:
-- Revisar la integridad de las traducciones de categorías.

SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE product_category_name IS NULL) AS category_nulos,
    COUNT(*) FILTER (WHERE product_category_name_english IS NULL) AS english_nulos
FROM raw.category_translation;


-- ============================================================
-- FIN DE LA PRIMERA ETAPA DE DATA PROFILING
-- ============================================================
-- Resultados preliminares:
-- - Se verificaron los registros de las nueve tablas.
-- - Se identificaron valores nulos en los comentarios
--   de order_reviews.
-- - Las demás columnas analizadas no presentaron nulos.
--
-- Próximos análisis:
-- - Detección de identificadores duplicados.
-- - Revisión de claves primarias potenciales.
-- - Integridad referencial.
-- - Rangos y consistencia de valores.
-- ============================================================
