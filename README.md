# RetailPro / TechStore — Proyecto de Data Analytics

Repositorio con las pre-entregas del curso de Data Analytics (Coderhouse, comisión 91075). Cada pre-entrega construye sobre la anterior: primero el modelo de datos, después las consultas de negocio.

| Pre-entrega | Tema | Archivo |
|---|---|---|
| PE1 | Brief del proyecto y preguntas de negocio | `Pre-entrega-1.pdf` |
| PE2 | Modelo de datos RetailPro | `Pre_entrega_2_Modelo_de_datos_RetailPro.pdf` |
| PE3 | Esquema normalizado y datos iniciales | `ventas_tech_db.sql` |
| PE4 | Consultas SQL de negocio | `m4_consultas_negocio.sql` |
| PE5 | Consultas con JOINs | `m5_consultas_joins.sql` |
| PE6 | Pipeline ETL con Power Query y M | `Pipeline_ETL_Puma_Astrid.pbix` · `Pipeline_ETL_Puma_Astrid.pdf` · `RetailPro_ETL_Dataset_.xlsx` |
| PE7 | Boceto del dashboard RetailPro | `PE7_Dashboard-RetailPro.png` |
| PE8 | Modelo de datos y medidas DAX | `Puma_Astrid_Checkpoint2.pbix` · `Puma_Astrid_Checkpoint2.pdf` |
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

---

# PE6: Pipeline ETL con Power Query y M

📄 **Documentación paso a paso:** [`Pipeline_ETL_Puma_Astrid.pdf`](Pipeline_ETL_Puma_Astrid.pdf). Incluye capturas de los pasos aplicados en cada tabla, la tabla de transformaciones con el *qué* y el *por qué* de cada decisión, y el código M documentado.

## Limpieza y modelado de datos de RetailPro en Power BI 

Pipeline ETL construido en Power Query sobre un dataset ampliado de RetailPro (`RetailPro_ETL_Dataset_.xlsx`, provisto por el curso), con datos sucios a propósito: duplicados, nulos y valores inconsistentes. El resultado son tablas limpias, tipadas y listas para modelar.

### 🧹 Problemas detectados y cómo se resolvieron

| Problema | Dónde | Decisión |
|---|---|---|
| **Duplicados** | Clientes (4), Productos (2), Ventas (28) | Eliminados con `Table.Distinct` sobre la clave de cada tabla |
| **Nulos en texto** | `canal` (38) y campos de clientes | Reemplazados por `"Sin dato"`, para no perder la fila y dejar visible el faltante |
| **Nulos en números y fechas** | `costo` (4), `stock` (3), `total_venta` (9), `hora_venta` (29) | **Conservados como nulos:** no se inventan valores |
| **Valores inconsistentes** | `canal`, `segmento`, `activo` ("Sí", "SI", "No") | Normalizados (`Text.Proper`, reemplazos) y `activo` convertido a tipo lógico (true/false) |

### 📊 Antes y después

| Tabla | Filas originales | Filas limpias |
|---|---|---|
| Clientes | 244 | 240 |
| Productos | 47 | 45 |
| Ventas | 4 847 | 4 819 |
| Categorías | 7 | 7 |
| Territorios | 8 | 8 |

### 🔗 Enriquecimiento
`Fact_Ventas` se enriqueció con **Merge (Left Outer)**, el equivalente a un `LEFT JOIN`, para traer `nombre_producto` desde `Dim_Productos` y `nombre_categoria` desde `Dim_Categorias`. Se usó Left Outer para no perder ninguna venta aunque no encontrara pareja.

### 🧠 Aprendizajes
- **No inventar datos:** un nulo honesto es mejor que un valor imputado sin criterio.
- **Normalizar antes de agrupar:** "Sí", "SI" y "si" son tres categorías distintas para Power BI.
- **Mejora para próximas versiones (feedback del profesor):** agregar un **control de coincidencias después de cada Merge**, para verificar cuántas filas encontraron pareja y que el total de filas no cambie.
- **Pensar en el uso posterior:** los nulos de `costo` se conservaron sabiendo que, en DAX, un nulo se comporta como 0 en las restas. Por eso los cálculos de margen deben excluir los productos sin costo.

### 🛠️ Herramientas
Power BI Desktop · Power Query · Lenguaje M

---

# PE7: Boceto del dashboard RetailPro
## Planificar antes de construir

Boceto (wireframe) del dashboard ejecutivo que se construirá en Power BI. Define qué información mostrar, dónde ubicarla y por qué, antes de abrir la herramienta.

![Boceto del dashboard RetailPro](PE7_Dashboard-RetailPro.png)

### 🎯 Propósito
Permitir al gerente de RetailPro identificar qué categoría explica la caída de 14% en las ventas de Q3 frente a Q2, con unidades estables, para ajustar la estrategia comercial por tipo de producto o canal.

### 🗺️ Estructura (patrón de lectura en Z)

| Zona | Contenido | Pregunta del brief (PE1) |
|---|---|---|
| Segmentadores | Período · Canal · Región | P3 (regiones) y P4 (canales) |
| **Zona de Oro** | Ventas YTD · Ticket promedio · Margen bruto % · Variación YoY | P1 (precio, volumen o mix) |
| Media izquierda | Líneas: ventas vs. unidades por trimestre (eje secundario) | P1 |
| Media derecha | Barras: ventas por categoría, Q2 vs Q3 (Computación resaltada) | P2 |
| Inferior | Tabla: top productos con variación % de ventas y unidades | Detalle de P1 y P2 |

### 🧠 Decisiones de diseño
- **Ventas y unidades en el mismo gráfico:** hace visible la contradicción central del problema (las ventas caen con unidades estables) sin usar un KPI extra.
- **Comparación YoY además de QoQ:** al comparar Q3 2026 con Q3 2025, el resultado es casi igual (+0.7%). Esto sugiere que parte de la caída se explica porque Q2 2026 fue excepcionalmente alto (+18% vs Q2 2025), y no solo por un mal Q3. El KPI YoY controla la estacionalidad.
- **Margen bruto %:** el dataset incluye costo y descuento, lo que permite evaluar si los descuentos para cerrar ventas reducen la rentabilidad.
- **Canal y región como segmentadores:** cubren las preguntas 3 y 4 sin sumar gráficos. El dashboard se mantiene en 7 elementos.
- **Color con intención:** gris para el contexto y naranja solo para la categoría que explica la caída.
- **Revelación progresiva:** resumen (KPIs) → análisis (categoría y tendencia) → detalle (productos).

### 🛠️ Herramientas
Figma (wireframe) · Principios de jerarquía visual y storytelling con datos

---

# PE8: Modelo de datos con relaciones y medidas DAX
## Darle inteligencia al modelo

Continuación del pipeline ETL de la PE6 (`Pipeline_ETL_Puma_Astrid.pbix`): se construyó un modelo en estrella con relaciones 1:N, una tabla calendario y cinco medidas DAX fundamentales.

📄 **Documentación:** [`Puma_Astrid_Checkpoint2.pdf`](Puma_Astrid_Checkpoint2.pdf) · **Modelo:** `Puma_Astrid_Checkpoint2.pbix`

### 🗺️ Modelo de datos

| Relación (1 → N) | Nota |
|---|---|
| `Dim_Clientes` → `Fact_Ventas` | Por `id_cliente` |
| `Dim_Productos` → `Fact_Ventas` | Por `id_producto` |
| `Dim_Categorias` → `Dim_Productos` | La categoría describe al producto, no a la venta |
| `Dim_Fechas` → `Fact_Ventas` | Calendario creado con `CALENDAR` y marcado como tabla de fechas |
| `Dim_Territorios` → `Dim_Clientes` | Dimensión geográfica del cliente |

Todas las relaciones son activas y con dirección de filtro única.

### 📐 Medidas DAX (tabla `_Medidas`)

| Medida | Función clave | Qué responde |
|---|---|---|
| Total Ventas | `SUM` | Facturación en el contexto actual |
| Ventas Online | `CALCULATE` | Facturación del canal Online |
| Ventas YTD | `TOTALYTD` | Acumulado del año a la fecha |
| Ventas LY | `SAMEPERIODLASTYEAR` | Mismo período del año anterior |
| % Crecimiento Anual | `VAR` + `DIVIDE` | Variación contra el año anterior, sin errores por división por cero |

### ✅ Validación (matriz por mes y año)
- **Ventas YTD** acumula mes a mes y se reinicia en enero 2026: YTD febrero 2025 = 161,867.03 = enero (82,776.70) + febrero (79,090.33).
- **Ventas LY** muestra BLANK en 2025 (no hay datos de 2024) y los valores de 2025 en 2026.
- **Crecimiento acumulado enero–septiembre 2026:** +8.06% frente al mismo período de 2025.

### 🧠 Decisiones y aprendizajes
- **Se eliminó la relación `Dim_Categorias` → `Fact_Ventas`:** creaba dos caminos hacia categorías y Power BI desactivaba la relación con productos. La categoría se obtiene a través de `Dim_Productos`.
- **Columnas calculadas en el calendario y medidas para los valores:** las columnas sirven para agrupar y filtrar; las medidas, para calcular según el contexto de filtro.
- **Mes Nombre ordenado por Mes Número:** evita que los meses aparezcan en orden alfabético.
- **Subtotales de columna desactivados en la matriz:** sumar dos años distorsionaba el % de crecimiento (comparaba dos años contra uno).
- **Limitación:** `total_venta` conserva 9 nulos del ETL, así que Total Ventas puede estar levemente subestimado.

### 🛠️ Herramientas
Power BI Desktop · Modelado en estrella · DAX (`CALCULATE`, `TOTALYTD`, `SAMEPERIODLASTYEAR`, `VAR`, `DIVIDE`)
