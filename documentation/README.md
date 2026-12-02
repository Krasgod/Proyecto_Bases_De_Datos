# Project Documentation

This directory contains the technical documentation of the Olist database project.

## Planned documents

1. `data_dictionary.md` — Description of the dataset attributes, data types, and meanings.
2. `functional_dependencies.md` — Identification and explanation of functional and multivalued dependencies.
3. `er_diagram.png` — Entity-Relationship diagram of the normalized database.

These documents will be updated throughout the development of the project.

## Modelo entidad-relación y normalización

El modelo relacional se construyó a partir del análisis de las nueve tablas originales del dataset Olist. Se identificaron las entidades principales, sus claves primarias, claves foráneas y relaciones.

La estructura propuesta contempla las siguientes entidades:

- **Customer profiles:** identifica a los consumidores mediante `customer_unique_id`.
- **Customers:** almacena los registros de cliente y su información geográfica.
- **Orders:** contiene la información general de cada pedido.
- **Order items:** registra los artículos asociados a cada pedido.
- **Order payments:** almacena los pagos realizados por pedido.
- **Order reviews:** contiene las reseñas asociadas a los pedidos.
- **Products:** almacena los atributos de los productos.
- **Sellers:** contiene la información de los vendedores.
- **Categories:** almacena las categorías originales de los productos.
- **Category translations:** conserva las traducciones disponibles de las categorías.
- **Geolocation:** almacena las ubicaciones geográficas identificadas mediante una clave artificial.

### Justificación de la normalización

Se separaron los artículos, pagos y reseñas de los pedidos debido a sus relaciones de uno a muchos. Esta descomposición evita la multiplicación de registros cuando un pedido contiene varios artículos y pagos.

También se separaron los perfiles de consumidores de los registros de clientes, ya que un mismo `customer_unique_id` puede aparecer asociado con distintos `customer_id`.

Las traducciones se almacenaron en una entidad independiente para contemplar las categorías que no cuentan con traducción al inglés.

Finalmente, la tabla de geolocalización requiere una clave artificial porque un mismo código postal puede estar asociado con múltiples ubicaciones y existen registros geográficos repetidos.

La información original se conserva en el esquema `raw`, mientras que las transformaciones y validaciones se realizan en `staging`.

### Primera Forma Normal (1FN)

El modelo cumple con la Primera Forma Normal debido a que los atributos contienen valores atómicos y no existen grupos repetitivos dentro de las columnas.

Asimismo, cada entidad cuenta con una clave primaria que permite identificar sus registros de manera única. En las tablas de detalle se utilizan claves compuestas, debido a que un identificador individual no es suficiente para garantizar la unicidad de cada registro.

Entre ellas destacan `(order_id, order_item_id)` para los artículos, `(order_id, payment_sequential)` para los pagos y `(review_id, order_id)` para las reseñas.


### Segunda Forma Normal (2FN)

El modelo se diseñó considerando que los atributos no clave deben depender de la totalidad de su clave primaria.

En particular, la tabla `order_items` utiliza una clave compuesta por `order_id` y `order_item_id`. La exploración confirmó que `order_item_id` no identifica un artículo de manera independiente, ya que su numeración se reinicia en cada pedido.

Por lo tanto, se conserva la combinación de ambas columnas como clave primaria. Los atributos descriptivos del artículo, como `product_id`, `seller_id`, `price` y `freight_value`, corresponden al artículo específico identificado por dicha combinación.

### Tercera Forma Normal (3FN)

Para alcanzar la Tercera Forma Normal se identificaron dependencias transitivas entre atributos.

Un ejemplo se encuentra en los productos y sus categorías. El identificador del producto determina su categoría, mientras que el nombre de la categoría determina su traducción al inglés.

Se identificó la siguiente dependencia funcional:

`product_category_name → product_category_name_english`

La validación en PostgreSQL no encontró categorías con múltiples traducciones distintas. Por ello, se decidió separar las categorías y sus traducciones de la entidad de productos, evitando almacenar repetidamente información descriptiva.

### Cuarta Forma Normal (4FN)

Para evaluar la Cuarta Forma Normal se analizaron las dependencias multivaluadas presentes en los pedidos.

Se identificaron 275 pedidos que contienen simultáneamente varios artículos y varios pagos. Al combinar ambas relaciones en una sola tabla, se producirían combinaciones entre cada artículo y cada pago, generando redundancia y posibles errores en las agregaciones.

Por esta razón, se mantienen las entidades `order_items` y `order_payments` separadas, relacionadas individualmente con `orders`.

Esta descomposición permite representar de manera independiente los artículos y los pagos asociados a cada pedido, evitando la multiplicación artificial de registros.