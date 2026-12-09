# RetailPro | Proyecto de Data Analytics

**Análisis de datos de una distribuidora de tecnología mediante SQL Server y Power BI.**

Repositorio del proyecto desarrollado para el curso de Data Analytics de Coderhouse (comisión 91075). Documenta el proceso completo: desde el planteamiento del problema de negocio y la construcción de una base de datos relacional hasta la transformación, modelado y análisis de datos en Power BI.

---

## 1. Objetivo del proyecto

RetailPro es una distribuidora ficticia de tecnología. El proyecto busca construir una solución de análisis de datos que permita transformar información comercial en indicadores útiles para la toma de decisiones.

El trabajo se desarrolla progresivamente en dos etapas:

- **SQL Server:** construcción de la base de datos, consultas de negocio y enriquecimiento de información mediante JOINs.
- **Power BI:** limpieza y transformación de datos (ETL), modelado dimensional, creación de medidas DAX y diseño de un dashboard ejecutivo.

## 2. Herramientas utilizadas

| Herramienta | Uso |
|---|---|
| SQL Server Express / SSMS | Creación de base de datos y consultas T-SQL |
| Power BI Desktop | Transformación, modelado y visualización |
| Power Query / Lenguaje M | Proceso ETL y limpieza de datos |
| DAX | Creación de medidas e indicadores |
| GitHub | Control de versiones y documentación del proyecto |

## 3. Estructura del repositorio

El proyecto está organizado por pre-entregas, siguiendo el orden de desarrollo:

| Etapa | Entregable | Contenido |
|---|---|---|
| PE1 | `Pre-entrega-1.pdf` | Brief, problema de negocio, preguntas de análisis y KPIs. |
| PE2 | `Pre_entrega_2_Modelo_de_datos_RetailPro.pdf` | Diseño del modelo relacional y normalización. |
| PE3 | `ventas_tech_db.sql` | Creación de la base de datos, tablas, relaciones y carga inicial. |
| PE4 | `m4_consultas_negocio.sql` | Consultas SQL para responder preguntas comerciales. |
| PE5 | `m5_consultas_joins.sql` | Cruce de tablas, enriquecimiento y validación de información. |
| PE6 | `Pipeline_ETL_Puma_Astrid.pbix` y `Pipeline_ETL_Puma_Astrid.pdf` | Limpieza y transformación de datos con Power Query. |
| PE6 | `RetailPro_ETL_Dataset_.xlsx` | Dataset ampliado utilizado en el proceso ETL. |
| PE7 | `PE7_Dashboard-RetailPro.png` | Boceto del dashboard ejecutivo. |
| PE8 | `Puma_Astrid_Checkpoint2.pbix` y `Puma_Astrid_Checkpoint2.pdf` | Modelo dimensional y medidas DAX. |

## 4. Desarrollo del proyecto

### PE1–PE2 | Planteamiento y diseño de datos

Se define el contexto de negocio, las preguntas que orientan el análisis y los indicadores necesarios para responderlas.

Posteriormente, se diseña un modelo relacional normalizado en tercera forma normal (3NF), separando clientes, productos, categorías y ventas para reducir redundancias y mantener la integridad de los datos.

### PE3 | Construcción de la base de datos

Se implementa el modelo en SQL Server mediante la base `Ventas_Tech_DB`.

**Tablas del modelo:**

| Tabla | Granularidad | Descripción |
|---|---|---|
| `categorias` | Una fila por categoría | Clasificación de productos. |
| `clientes` | Una fila por cliente | Información de los clientes. |
| `productos` | Una fila por producto | Catálogo y relación con categorías. |
| `ventas` | Una fila por venta | Registro de transacciones comerciales. |

**Relaciones principales:**

- `categorias` → `productos`: relación 1:N.
- `productos` → `ventas`: relación 1:N.
- `clientes` → `ventas`: relación 1:N.

El script incorpora claves primarias y foráneas, restricciones `UNIQUE`, valores por defecto y tipos de datos adecuados para cada atributo.

**Validación de la carga inicial:**

| Tabla | Registros |
|---|---:|
| Categorías | 4 |
| Clientes | 5 |
| Productos | 6 |
| Ventas | 10 |

**Decisión técnica:** se utiliza `DECIMAL(10,2)` para los valores monetarios, evitando los problemas de precisión de los tipos aproximados como `FLOAT`. También se conserva `precio_unitario` en la tabla de ventas para registrar el precio aplicado en el momento de cada transacción.

### PE4 | Consultas de negocio con SQL

Se desarrollan consultas sobre la tabla `ventas` para responder preguntas comerciales utilizando agregaciones, agrupaciones, filtros y expresiones condicionales.

**Técnicas aplicadas:** `SUM`, `AVG`, `COUNT`, `GROUP BY`, `HAVING`, `TOP`, CTE y `CASE WHEN`.

**Resultados principales (marzo de 2024):**

| Indicador | Resultado |
|---|---:|
| Facturación total | 6,444.00 |
| Cantidad de pedidos | 10 |
| Ticket promedio | 644.40 |

**Hallazgos identificados:**

- **Concentración de ingresos:** el producto 1 (Laptop Pro 15) genera aproximadamente el 56% de la facturación.
- **Volumen frente a valor:** el producto 2 (Mouse Inalámbrico) registra 13 unidades vendidas, pero genera 364.00.
- **Clientes de alto valor:** los clientes 1 y 5 registran los mayores importes de compra, lo que permite explorar oportunidades de venta cruzada.

**Aprendizaje:** se diferencia el conteo de transacciones (`COUNT`) de la suma de unidades (`SUM`) y se utiliza `HAVING` para filtrar resultados agregados.

### PE5 | Integración de tablas mediante JOINs

Se amplía el análisis mediante el cruce de las cuatro tablas del modelo relacional.

**Consultas desarrolladas:**

| Consulta | Objetivo | Técnica |
|---|---|---|
| 1 | Obtener información enriquecida de cada venta. | `INNER JOIN` |
| 2 | Identificar clientes sin compras. | `LEFT JOIN` + `IS NULL` |
| 3 | Identificar productos sin ventas. | `LEFT JOIN` + `IS NULL` |
| 4 | Comparar la facturación semanal. | `UNION ALL` + `GROUP BY` |

**Resultados y hallazgos:**

- La consulta base devuelve 10 registros, uno por cada venta.
- Ninguno de los 5 clientes está sin compras.
- Los 6 productos registran ventas durante el período analizado.
- La categoría Computación concentra el 77% de la facturación (4,950 de 6,444).
- La semana 2 registra una facturación 22% inferior a la semana 1.

**Validación:** la suma de la facturación semanal coincide con la facturación total del mes. Asimismo, se verifica que los JOINs no dupliquen ni descarten registros.

La primera consulta constituye la fuente de datos enriquecida para el análisis posterior en Power BI.

### PE6 | ETL: limpieza y transformación de datos

Se desarrolla un pipeline ETL en Power Query utilizando un dataset ampliado proporcionado por el curso.

A diferencia de las primeras etapas, que trabajan con 10 ventas de marzo de 2024, esta etapa utiliza información comercial de enero de 2025 a septiembre de 2026.

**Volumen de datos después de la limpieza:**

| Tabla | Registros originales | Registros finales |
|---|---:|---:|
| Clientes | 244 | 240 |
| Productos | 47 | 45 |
| Ventas | 4,847 | 4,819 |
| Categorías | 7 | 7 |
| Territorios | 8 | 8 |

**Principales transformaciones:**

| Problema identificado | Tratamiento aplicado |
|---|---|
| Registros duplicados | Eliminación mediante `Table.Distinct`, utilizando las claves de cada tabla. |
| Nulos en campos de texto | Reemplazo por "Sin dato" cuando corresponde. |
| Nulos en campos numéricos y fechas | Conservación de los valores nulos, sin imputaciones arbitrarias. |
| Valores inconsistentes | Normalización de categorías y conversión de tipos de datos. |

Posteriormente, se utiliza `Merge Queries` con tipo de combinación Left Outer para enriquecer la tabla de ventas con atributos de productos y categorías, evitando descartar transacciones sin coincidencia.

**Criterio aplicado:** preservar la información original y no inventar valores cuando no existe evidencia suficiente para completarlos.

**Documentación complementaria:** `Pipeline_ETL_Puma_Astrid.pdf`, que contiene las transformaciones realizadas, sus justificaciones y el código M.

### PE7 | Diseño del dashboard ejecutivo

Se desarrolla un boceto del dashboard antes de su implementación en Power BI, definiendo la jerarquía visual, los indicadores y los gráficos necesarios para responder las preguntas del negocio.

**Objetivo analítico:** identificar qué categoría explica la caída del 14% en las ventas de Q3 frente a Q2, considerando que las unidades vendidas se mantienen estables.

**Componentes definidos:**

- KPIs: ventas YTD, ticket promedio, margen bruto y variación interanual.
- Evolución temporal: comparación de ventas y unidades por trimestre.
- Análisis por categoría: comparación de facturación entre Q2 y Q3.
- Detalle comercial: ranking de productos y variación de ventas y unidades.
- Segmentadores: período, canal y región.

El diseño prioriza una lectura progresiva: primero los indicadores generales, después los factores que explican el comportamiento y finalmente el detalle por producto.

### PE8 | Modelado dimensional y medidas DAX

Se construye el modelo analítico en estrella para facilitar la exploración de los datos y el cálculo de indicadores en Power BI.

**Estructura del modelo:**

| Relación | Clave |
|---|---|
| `Dim_Clientes` → `Fact_Ventas` | `id_cliente` |
| `Dim_Productos` → `Fact_Ventas` | `id_producto` |
| `Dim_Categorias` → `Dim_Productos` | Categoría del producto |
| `Dim_Fechas` → `Fact_Ventas` | Fecha de venta |
| `Dim_Territorios` → `Dim_Clientes` | Territorio del cliente |

Las relaciones son 1:N, activas y con dirección de filtro única.

**Medidas DAX desarrolladas:**

| Medida | Función | Propósito |
|---|---|---|
| Total Ventas | `SUM` | Calcular facturación. |
| Ventas Online | `CALCULATE` | Filtrar ventas del canal Online. |
| Ventas YTD | `TOTALYTD` | Calcular ventas acumuladas del año. |
| Ventas LY | `SAMEPERIODLASTYEAR` | Comparar con el período anterior. |
| % Crecimiento Anual | `VAR` + `DIVIDE` | Medir variación interanual. |

**Validaciones principales:**

- La medida YTD acumula correctamente las ventas mes a mes y se reinicia al comenzar el año.
- Ventas LY no devuelve valores para 2025 cuando no existe información de 2024.
- El crecimiento acumulado entre enero y septiembre de 2026 es de **8.06% frente al mismo período de 2025**.

**Decisión de modelado:** se evita una relación directa entre categorías y ventas, porque generaba caminos de filtrado alternativos. La categoría se obtiene a través de productos.

**Limitación:** se conservan 9 valores nulos en `total_venta` del proceso ETL. Por ello, los indicadores de facturación pueden estar ligeramente subestimados.

---

## 5. Cómo ejecutar el proyecto

### Requisitos

- SQL Server Express.
- SQL Server Management Studio (SSMS).
- Power BI Desktop.

### Ejecución de los scripts SQL

Para reproducir las primeras etapas, ejecutar los archivos en este orden:

| Orden | Archivo | Resultado |
|---|---|---|
| 1 | `ventas_tech_db.sql` | Crea la base `Ventas_Tech_DB` y carga los datos iniciales. |
| 2 | `m4_consultas_negocio.sql` | Ejecuta las consultas de análisis comercial. |
| 3 | `m5_consultas_joins.sql` | Ejecuta las consultas de integración de tablas. |

**Importante:** el script de creación utiliza instrucciones `DROP TABLE` para reconstruir las tablas. Su ejecución elimina las tablas existentes y sus datos. Utilizarlo únicamente en un entorno de práctica o después de respaldar la información.

### Ejecución en Power BI

1. Abrir `RetailPro_ETL_Dataset_.xlsx` para revisar el dataset ampliado.
2. Abrir `Pipeline_ETL_Puma_Astrid.pbix` para consultar el proceso ETL.
3. Revisar `Puma_Astrid_Checkpoint2.pbix` para consultar el modelo dimensional y las medidas DAX.

Los archivos PDF complementan los proyectos de Power BI con la documentación de las transformaciones y decisiones técnicas.

---

## 6. Consideraciones y limitaciones

- Las primeras consultas SQL utilizan una base de práctica de 10 ventas correspondientes a marzo de 2024. Sus resultados son descriptivos y no permiten establecer tendencias comerciales.
- El proceso ETL y el modelo dimensional utilizan un dataset ampliado de 4,819 ventas, correspondiente al período enero de 2025–septiembre de 2026. No deben mezclarse los resultados de ambas fuentes como si pertenecieran al mismo período.
- La base SQL inicial no incluye costos ni márgenes. Por tanto, la facturación no debe interpretarse como rentabilidad.
- Los valores nulos de `total_venta` conservados en el ETL pueden afectar ligeramente los indicadores de facturación.
- Las conclusiones comerciales deben interpretarse considerando el período, la cobertura y la calidad de los datos utilizados.

## 7. Resultado del proyecto

RetailPro documenta un flujo de trabajo de Data Analytics que conecta la gestión de datos con las necesidades de negocio:

**Modelo relacional → Consultas SQL → Integración de datos → ETL → Modelo dimensional → Medidas DAX → Análisis y visualización.**

El principal aprendizaje del proyecto es que un análisis confiable no depende únicamente de construir consultas o gráficos, sino de mantener la trazabilidad de los datos, justificar las transformaciones y validar que los indicadores respondan correctamente a las preguntas del negocio.

---

**Autora:** Astrid Puma Alvites  
**Programa:** Data Analytics – Coderhouse  
**Comisión:** 91075  
**Repositorio:** [RetailPro-SQL-DataAnalytics](https://github.com/astridpuma/RetailPro-SQL-DataAnalytics)
