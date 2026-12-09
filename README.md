# RetailPro / TechStore — Proyecto de Data Analytics

Repositorio con las pre-entregas del curso de Data Analytics (Coderhouse, comisión 91075). Cada pre-entrega construye sobre la anterior: primero el modelo de datos, después las consultas de negocio.

| Pre-entrega | Tema | Archivo |
|---|---|---|
| PE1 | Brief del proyecto y preguntas de negocio | `Pre-entrega-1.pdf` |
| PE2 | Modelo de datos RetailPro | `Pre_entrega_2_Modelo_de_datos_RetailPro.pdf` |
| PE3 | Esquema normalizado y datos iniciales | `ventas_tech_db.sql` |
| PE4 | Consultas SQL de negocio | `m4_consultas_negocio.sql` |
| PE5 | Consultas con JOINs | `m5_consultas_joins.sql` |
---

# PE3: Script SQL para esquema normalizado y datos iniciales
## Ventas_Tech_DB — Modelo relacional normalizado (3NF) en SQL Server

Pre-entrega 3 del curso de Data Analytics (Coderhouse). Creación del modelo de datos de TechStore (caso ficticio), una cadena de tiendas de tecnología: estructura, relaciones, carga inicial y validación. El script es autónomo: crea la base Ventas_Tech_DB si no existe, así que puede ejecutarse desde cero en cualquier instancia de SQL Server.

### 🗺️ Modelo de datos

    categorias (1) ──── (N) productos (1) ──── (N) ventas (N) ──── (1) clientes

| Tabla | Tipo | Una fila por… |
|---|---|---|
| categorias | Dimensión | Categoría de producto |
| clientes | Dimensión | Cliente |
| productos | Dimensión | Producto (con FK a su categoría) |
| ventas | Hechos | Transacción de venta (FK a cliente y producto) |

**¿Por qué una tabla categorias aparte?** Para no repetir el nombre de la categoría como texto en cada producto. Así cada dato vive en un solo lugar y el modelo cumple la tercera forma normal (3NF).

### ⚙️ Estructura del script ventas_tech_db.sql

| Sección | Qué hace | Sublenguaje |
|---|---|---|
| Configuración | Crea la base si no existe y se posiciona en ella (USE) | — |
| 1. DROP | Elimina las tablas en orden inverso a las dependencias (primero ventas, al final categorias), para no violar las FK | DDL |
| 2. CREATE | Crea las tablas padre antes que las hijas, con PK, FK, UNIQUE, DEFAULT y NOT NULL | DDL |
| 3. INSERT | Carga 25 registros con las columnas explícitas | DML |
| 4. VALIDACIÓN | Un SELECT * por tabla para confirmar la carga | DML |

El script es repetible: se puede ejecutar las veces que se quiera sin errores.

### 🧠 Decisiones de diseño
- **DECIMAL(10,2) para precio y precio_unitario:** el dinero necesita precisión exacta. FLOAT guarda aproximaciones que generan diferencias de centavos al sumar miles de ventas.
- **INT para stock y cantidad:** son variables discretas; los productos se venden en unidades enteras.
- **UNIQUE en email:** evita clientes duplicados con el mismo correo.
- **BIT con DEFAULT 1 en activo:** estado booleano; todo producto nuevo nace activo.
- **DEFAULT 0 en stock:** si no se informa el stock, se asume cero y no un valor desconocido.
- **precio_unitario también en ventas:** guarda el precio al momento de la venta, aunque el precio del producto cambie después.
- Columnas explícitas en cada INSERT: si mañana se agrega una columna a la tabla, el script sigue funcionando.

### ✅ Validación

| Tabla | Filas esperadas | Filas obtenidas |
|---|---|---|
| categorias | 4 | 4 |
| clientes | 5 | 5 |
| productos | 6 | 6 |
| ventas | 10 | 10 |

### ▶️ Cómo ejecutarlo
Abrir ventas_tech_db.sql en SSMS (SQL Server Express) y ejecutarlo completo.

### 🛠️ Herramientas
SQL Server Express · SSMS · T-SQL (DDL y DML) · Modelado relacional (3NF)

---

# PE4: Consultas SQL de negocio
## Extrayendo métricas clave con SQL

Consultas que responden las preguntas del equipo comercial sobre la base `Ventas_Tech_DB` de la PE3. Se trabaja solo sobre la tabla `ventas`, con IDs; los nombres de productos y clientes se incorporarán con `JOIN` en el módulo 5.

### 🔍 Las consultas

| # | Pregunta de negocio | Técnica SQL |
|---|---|---|
| 1 | ¿Cuánto facturamos por mes, con cuántos pedidos y qué ticket promedio? | `MONTH()`, `SUM`, `COUNT(*)`, `AVG`, `GROUP BY` |
| 2 | ¿Qué 5 productos generan más facturación? | `TOP 5`, `GROUP BY`, `ORDER BY ... DESC` |
| 3 | ¿Qué clientes compraron más de una vez y cuánto gastaron? | `GROUP BY` + `HAVING COUNT(*) > 1` |
| 4 | ¿Qué productos facturan por encima o por debajo del promedio por producto? | `WITH` (CTE), subconsulta, `CASE WHEN` |

El total facturado se calcula como `cantidad * precio_unitario`.

### ✅ Resultados clave

| Métrica | Valor |
|---|---|
| Facturación total (marzo 2024) | 6 444.00 |
| Pedidos | 10 |
| Ticket promedio | 644.40 |
| Producto líder | Producto 1: 3 600.00 (56% del total) |
| Promedio de facturación por producto | 1 074.00 (2 de 6 productos lo superan) |

### 💡 Hallazgos

1. **Concentración:** el producto 1 genera el 56% de la facturación, más que los otros cinco juntos. Es una dependencia alta: si sus ventas caen, la facturación total cae.
2. **Volumen frente a valor:** el producto 2 es el que más unidades vende (13), pero factura solo 364.00. Para saber si conviene impulsarlo, haría falta su costo (hoy no está en la base) y calcular su margen.
3. **Clientes de alto valor:** todos los clientes compraron 2 veces, pero los clientes 1 y 5 gastaron 2 640 y 2 100, frente a 510–674 del resto. Ambos compraron el producto 1 y un complemento, lo que sugiere explorar la venta cruzada.

### 🧠 Decisiones y aprendizajes
- **`COUNT(*)` para contar pedidos y `SUM(cantidad)` para contar unidades:** contar filas no es lo mismo que sumar cantidades.
- **`HAVING` en lugar de `WHERE`** para filtrar por un resultado agregado: `WHERE` filtra filas antes de agrupar; `HAVING` filtra grupos.
- **`WITH` para comparar contra un promedio de totales:** primero se calcula el total por producto y después el promedio de esos totales, no el promedio de las filas de venta.
- **Chequeo de consistencia:** total ÷ pedidos = ticket promedio (6 444 ÷ 10 = 644.40).

### ⚠️ Limitaciones
Son 10 ventas de un solo mes: los resultados describen lo que pasó, pero no permiten concluir tendencias.

### ▶️ Cómo ejecutarlo
Ejecutar primero `ventas_tech_db.sql` (PE3) para crear y cargar la base, y después `m4_consultas_negocio.sql` en SSMS.

### 🛠️ Herramientas
SQL Server Express · SSMS · T-SQL (agregaciones, `GROUP BY`, `HAVING`, CTE, `CASE WHEN`)

---

# PE5: Consultas con JOINs para el proyecto
## Cruzando tablas para enriquecer el análisis

Consultas que cruzan las tablas de `Ventas_Tech_DB` para obtener una vista enriquecida del negocio y detectar registros sin movimiento. La consulta 1 es la fuente de datos principal para el dashboard en Power BI.

### 🔍 Las consultas

| # | Pregunta de negocio | Técnica SQL | Resultado |
|---|---|---|---|
| 1 | ¿Qué información completa tiene cada venta? | `INNER JOIN` de 4 tablas | 10 filas (1 por venta) |
| 2 | ¿Qué clientes nunca compraron? (CRM) | `LEFT JOIN` + `WHERE ... IS NULL` | 0 de 5 clientes |
| 3 | ¿Qué productos no tienen ventas? (Producto) | `LEFT JOIN` + `WHERE ... IS NULL` | 0 de 6 productos |
| 4 | ¿Cuánto se facturó por semana? | `UNION ALL` con etiqueta literal + `GROUP BY` | Semana 1: 3 620 · Semana 2: 2 824 |

### 💡 Hallazgos
1. **Concentración por categoría:** Computación concentra el 77% de la facturación (4 950 de 6 444).
2. **Clientes:** 0 de 5 clientes nunca compraron. Para CRM, el foco es aumentar la recompra y captar nuevos leads.
3. **Catálogo:** 0 de 6 productos sin ventas: el catálogo completo rota. Con un solo mes de datos no se pueden identificar tendencias todavía.
4. **Evolución semanal:** la semana 2 facturó 22% menos que la semana 1, diferencia explicada principalmente por una venta de 2 laptops. Con 10 ventas, no es evidencia de una tendencia.

### 🧠 Decisiones y aprendizajes
- **`categorias` se une a través de `productos`** (`ventas → productos → categorias`), porque la categoría describe al producto, no a la venta.
- **Chequeo de sanidad del JOIN:** la vista base devuelve 10 filas, igual que la tabla `ventas`. Más filas indicarían duplicación; menos, ventas descartadas.
- **`LEFT JOIN` en todas las uniones de las consultas 2 y 3:** un `INNER JOIN` podría eliminar justo los registros sin pareja que se buscan.
- **`UNION ALL` y no `UNION`:** cada venta debe contarse una sola vez, aunque coincida en todos sus valores con otra.
- **Semanas de lunes a domingo, sin superposición ni huecos:** la suma de ambos períodos coincide con el total del mes (6 444).

### ▶️ Cómo ejecutarlo
Ejecutar primero `ventas_tech_db.sql` (PE3) y después `m5_consultas_joins.sql` en SSMS.

### 🛠️ Herramientas
SQL Server Express · SSMS · T-SQL (`INNER JOIN`, `LEFT JOIN`, `UNION ALL`, subconsultas)
