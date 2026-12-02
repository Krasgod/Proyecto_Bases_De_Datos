-- Calcular ingresos y unidades vendidas por categoría.

SELECT
    COALESCE(
        ct.product_category_name_english,
        c.product_category_name
    ) AS categoria,

    COUNT(*) AS articulos_vendidos,

    COUNT(DISTINCT oi.order_id) AS pedidos,

    ROUND(SUM(oi.price), 2) AS ingresos,

    ROUND(AVG(oi.price), 2) AS precio_promedio

FROM olist.order_items oi

JOIN olist.products p
    ON oi.product_id = p.product_id

JOIN olist.categories c
    ON p.category_id = c.category_id

LEFT JOIN olist.category_translations ct
    ON c.category_id = ct.category_id

GROUP BY
    c.category_id,
    c.product_category_name,
    ct.product_category_name_english

ORDER BY ingresos DESC

LIMIT 15;


-- 2. Distribución de pedidos por estado.

SELECT
    order_status,
    COUNT(*) AS total_pedidos,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS porcentaje

FROM olist.orders

GROUP BY order_status

ORDER BY total_pedidos DESC;


-- 3. Top 10 vendedores por ingresos.

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,

    COUNT(*) AS articulos_vendidos,

    COUNT(DISTINCT oi.order_id) AS pedidos,

    ROUND(SUM(oi.price), 2) AS ingresos

FROM olist.sellers s

JOIN olist.order_items oi
    ON s.seller_id = oi.seller_id

GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state

ORDER BY ingresos DESC

LIMIT 10;


-- 4. Ranking de vendedores por ingresos.

SELECT
    seller_id,
    seller_city,
    seller_state,
    ingresos,

    RANK() OVER (
        ORDER BY ingresos DESC
    ) AS posicion,

    ROUND(
        ingresos * 100.0 /
        SUM(ingresos) OVER (),
        2
    ) AS porcentaje_ingresos_top

FROM (
    SELECT
        s.seller_id,
        s.seller_city,
        s.seller_state,
        SUM(oi.price) AS ingresos

    FROM olist.sellers s

    JOIN olist.order_items oi
        ON s.seller_id = oi.seller_id

    GROUP BY
        s.seller_id,
        s.seller_city,
        s.seller_state
) AS ventas

ORDER BY posicion

LIMIT 10;


-- 5. Ticket promedio por pedido.

SELECT
    COUNT(*) AS total_pedidos_con_pago,

    ROUND(SUM(total_pedido), 2) AS ingresos_totales,

    ROUND(AVG(total_pedido), 2) AS ticket_promedio,

    ROUND(MAX(total_pedido), 2) AS pedido_mayor,

    ROUND(MIN(total_pedido), 2) AS pedido_menor

FROM (
    SELECT
        order_id,
        SUM(payment_value) AS total_pedido

    FROM olist.order_payments

    GROUP BY order_id
) AS pagos;


-- 6. Análisis de ingresos por método de pago.

SELECT
    payment_type,

    COUNT(*) AS transacciones,

    COUNT(DISTINCT order_id) AS pedidos,

    ROUND(SUM(payment_value), 2) AS ingresos,

    ROUND(AVG(payment_value), 2) AS pago_promedio,

    ROUND(
        SUM(payment_value) * 100.0 /
        SUM(SUM(payment_value)) OVER (),
        2
    ) AS porcentaje_ingresos

FROM olist.order_payments

GROUP BY payment_type

ORDER BY ingresos DESC;


-- 7. Evolución mensual de pedidos e ingresos.

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS mes,

    COUNT(DISTINCT o.order_id) AS pedidos,

    ROUND(SUM(op.total_pedido), 2) AS ingresos,

    ROUND(AVG(op.total_pedido), 2) AS ticket_promedio

FROM olist.orders o

JOIN (
    SELECT
        order_id,
        SUM(payment_value) AS total_pedido
    FROM olist.order_payments
    GROUP BY order_id
) op ON o.order_id = op.order_id

GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)

ORDER BY mes;


-- 8. Ingresos por estado de los vendedores.

SELECT
    s.seller_state AS estado,

    COUNT(DISTINCT s.seller_id) AS vendedores,

    COUNT(DISTINCT oi.order_id) AS pedidos,

    COUNT(*) AS articulos_vendidos,

    ROUND(SUM(oi.price), 2) AS ingresos,

    ROUND(AVG(oi.price), 2) AS precio_promedio

FROM olist.sellers s

JOIN olist.order_items oi
    ON s.seller_id = oi.seller_id

GROUP BY s.seller_state

ORDER BY ingresos DESC;


-- 9. Productos más vendidos por cantidad e ingresos.

SELECT
    p.product_id,

    COALESCE(
        ct.product_category_name_english,
        c.product_category_name
    ) AS categoria,

    COUNT(*) AS unidades_vendidas,

    COUNT(DISTINCT oi.order_id) AS pedidos,

    ROUND(SUM(oi.price), 2) AS ingresos,

    ROUND(AVG(oi.price), 2) AS precio_promedio

FROM olist.products p

JOIN olist.order_items oi
    ON p.product_id = oi.product_id

LEFT JOIN olist.categories c
    ON p.category_id = c.category_id

LEFT JOIN olist.category_translations ct
    ON c.category_id = ct.category_id

GROUP BY
    p.product_id,
    c.product_category_name,
    ct.product_category_name_english

ORDER BY unidades_vendidas DESC

LIMIT 15;


-- 10. Análisis de tiempos de entrega por estado del comprador.

SELECT
    c.customer_state AS estado,

    COUNT(*) AS pedidos_entregados,

    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date -
                    o.order_purchase_timestamp
                )
            ) / 86400
        ), 2
    ) AS dias_promedio_entrega,

    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    o.order_estimated_delivery_date -
                    o.order_delivered_customer_date
                )
            ) / 86400
        ), 2
    ) AS dias_promedio_antes_estimacion,

    ROUND(
        COUNT(*) FILTER (
            WHERE o.order_delivered_customer_date >
                  o.order_estimated_delivery_date
        ) * 100.0 / COUNT(*),
        2
    ) AS porcentaje_entregas_tardias

FROM olist.orders o

JOIN olist.customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY c.customer_state

ORDER BY dias_promedio_entrega DESC;