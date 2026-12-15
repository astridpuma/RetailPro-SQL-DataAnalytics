# RetailPro | Proyecto de Data Analytics

**Análisis de datos de una distribuidora de tecnología mediante SQL Server y Power BI.**

Este repositorio documenta el desarrollo de una solución de análisis de datos para RetailPro, una distribuidora ficticia de tecnología. El proyecto abarca desde el planteamiento del problema de negocio y la construcción de una base de datos relacional hasta la transformación, el modelado analítico y la preparación de indicadores en Power BI.

---

## 1. Objetivo y alcance

El objetivo es transformar datos comerciales en información que permita responder preguntas de negocio y apoyar la toma de decisiones.

El desarrollo se organiza en dos etapas conectadas:

- **SQL Server:** diseño e implementación de la base de datos, consultas comerciales e integración de tablas.
- **Power BI:** limpieza y transformación (ETL), modelado dimensional, medidas DAX y diseño de visualizaciones.

## 2. Herramientas

| Herramienta | Uso |
|---|---|
| SQL Server Express / SSMS | Creación de la base de datos, consultas T-SQL y estadística descriptiva |
| Power BI Desktop | Transformación, modelado y visualización |
| Power Query / Lenguaje M | Limpieza y transformación de datos |
| DAX | Cálculo de medidas e indicadores |
| ChatGPT (versión gratuita) | Asistencia en revisión de código, hallazgos y documentación, con validación propia (PE9) |
| GitHub | Versionado y documentación del proyecto |

## 3. Navegación del repositorio

| Etapa | Archivo(s) | Contenido |
|---|---|---|
| PE1 | `Pre-entrega-1.pdf` | Brief, problema de negocio, preguntas de análisis y KPIs. |
| PE2 | `Pre_entrega_2_Modelo_de_datos_RetailPro.pdf` | Diseño del modelo relacional y normalización. |
| PE3 | `ventas_tech_db.sql` | Creación de la base de datos, tablas, relaciones y carga inicial. |
| PE4 | `m4_consultas_negocio.sql` | Consultas SQL para responder preguntas comerciales. |
| PE5 | `m5_consultas_joins.sql` | Integración de tablas y consultas de validación. |
| PE6 | `Pipeline_ETL_Puma_Astrid.pbix`, `Pipeline_ETL_Puma_Astrid.pdf`, `RetailPro_ETL_Dataset_.xlsx` | Limpieza y transformación de datos con Power Query. |
| PE7 | `PE7_Dashboard-RetailPro.png` | Boceto del dashboard ejecutivo. |
| PE8 | `Puma_Astrid_Checkpoint2.pbix`, `Puma_Astrid_Checkpoint2.pdf` | Modelo dimensional y medidas DAX. |
| PE9 | `Puma_Astrid_PE9.pdf` | Uso de IA en el flujo del proyecto: optimización SQL, hallazgos, documentación y reflexión. |
| PE10 | `m10_estadistica_parte1.sql`, `m10_RetailPro_parte2.pbix`, `PE10_Validacion_Estadistica_Puma_Astrid.pdf` | Validación estadística de los KPIs: media, mediana, dispersión y valores atípicos. |

---

## 4. Desarrollo del proyecto

### PE1–PE2 | Planteamiento del problema y diseño de datos

**Qué se desarrolla**

Se define el contexto de RetailPro, las preguntas que orientan el análisis y los indicadores necesarios para responderlas. A partir de ese alcance se diseña un modelo relacional normalizado en tercera forma normal (3NF).

**Para qué sirve**

Establece qué necesita conocer el negocio y cómo organizar los datos para responder esas preguntas con consistencia, evitando redundancias y manteniendo la integridad referencial.

**Entregables y contexto**

- `Pre-entrega-1.pdf`: brief, problema de negocio, preguntas de análisis y KPIs.
- `Pre_entrega_2_Modelo_de_datos_RetailPro.pdf`: estructura del modelo relacional y decisiones de normalización.

**Criterios aplicados**

- Separar clientes, productos, categorías y ventas en entidades relacionadas.
- Utilizar claves primarias y foráneas para representar las relaciones.
- Definir las necesidades analíticas antes de construir las consultas.

### PE3 | Construcción de la base de datos

**Qué se desarrolla**

Se implementa en SQL Server el modelo relacional mediante la base `Ventas_Tech_DB`. El script `ventas_tech_db.sql` crea las tablas, define sus restricciones y carga los datos iniciales.

**Para qué sirve**

Proporciona una fuente estructurada y consistente para desarrollar las consultas comerciales de la PE4 y las consultas de integración de la PE5.

**Contexto del modelo**

| Tabla | Una fila representa | Relación |
|---|---|---|
| `categorias` | Una categoría | Una categoría puede tener varios productos. |
| `clientes` | Un cliente | Un cliente puede tener varias ventas. |
| `productos` | Un producto | Un producto pertenece a una categoría y puede aparecer en varias ventas. |
| `ventas` | Una operación de venta de un producto | Cada registro referencia un cliente y un producto. |

Relaciones principales:

- `categorias` → `productos`: 1:N.
- `clientes` → `ventas`: 1:N.
- `productos` → `ventas`: 1:N.

**Resultados de la carga inicial**

| Tabla | Registros |
|---|---:|
| Categorías | 4 |
| Clientes | 5 |
| Productos | 6 |
| Ventas | 10 |

**Precisiones técnicas**

- Se utilizan claves primarias y foráneas, `UNIQUE`, `DEFAULT` y restricciones `NOT NULL`.
- Se utiliza `DECIMAL(10,2)` para valores monetarios, evitando la aproximación de tipos como `FLOAT`.
- `precio_unitario` se conserva en `ventas` para registrar el precio aplicado en el momento de la transacción.
- El script utiliza instrucciones `DROP TABLE` para reconstruir las tablas en orden inverso a sus dependencias. **Su ejecución elimina las tablas existentes y sus datos:** utilizarlo únicamente en un entorno de práctica o después de realizar un respaldo.

**Flujo de ejecución**

1. Abrir `ventas_tech_db.sql` en SQL Server Management Studio.
2. Ejecutar el script para crear la base, las tablas y cargar los registros.
3. Revisar los resultados de validación de cada tabla.

### PE4 | Consultas de negocio con SQL

**Qué se desarrolla**

Se construyen consultas sobre la tabla `ventas` para responder preguntas comerciales mediante agregaciones, agrupaciones, filtros y expresiones condicionales.

**Para qué sirve**

Permite obtener indicadores iniciales de facturación, identificar productos relevantes y analizar el comportamiento de compra de los clientes.

**Contexto de las consultas**

| Análisis | Pregunta de negocio | Técnicas principales |
|---|---|---|
| Resumen mensual | ¿Cuánto se facturó, cuántos pedidos hubo y cuál fue el ticket promedio? | `MONTH()`, `SUM`, `COUNT`, `AVG`, `GROUP BY` |
| Ranking de productos | ¿Qué productos generan mayor facturación? | `TOP`, `GROUP BY`, `ORDER BY` |
| Clientes recurrentes | ¿Qué clientes compraron más de una vez y cuánto gastaron? | `GROUP BY`, `HAVING` |
| Comparación contra promedio | ¿Qué productos facturan por encima o por debajo del promedio? | CTE, subconsulta, `CASE WHEN` |

El importe de cada registro se calcula como `cantidad * precio_unitario`. En esta etapa se consulta principalmente la tabla `ventas`; los nombres de clientes y productos se incorporan posteriormente mediante JOINs.

**Resultados principales — marzo de 2024**

| Indicador | Resultado |
|---|---:|
| Facturación total | 6,444.00 |
| Cantidad de pedidos | 10 |
| Ticket promedio | 644.40 |

**Hallazgos**

- **Concentración de ingresos:** el producto 1 (Laptop Pro 15) genera 3,600.00, aproximadamente el 56% de la facturación.
- **Volumen frente a valor:** el producto 2 (Mouse Inalámbrico) registra 13 unidades vendidas y genera 364.00.
- **Clientes de mayor facturación:** los clientes 1 y 5 registran los mayores importes de compra. Sus compras permiten explorar oportunidades de venta cruzada.

**Criterios y precisiones técnicas**

- `COUNT(*)` cuenta registros o pedidos; `SUM(cantidad)` suma unidades. No representan lo mismo.
- `WHERE` filtra filas antes de agrupar; `HAVING` filtra grupos después de la agregación.
- Para comparar la facturación por producto contra el promedio, primero se calcula el total de cada producto y luego el promedio de esos totales.
- El ticket promedio se valida mediante la relación facturación total / cantidad de pedidos: 6,444 / 10 = 644.40.
- La muestra contiene 10 ventas de un solo mes. Los resultados describen marzo de 2024, pero no permiten concluir tendencias ni estacionalidad.
- La base inicial no incluye costos; por lo tanto, la facturación no debe interpretarse como rentabilidad.

**Flujo de ejecución**

Ejecutar primero `ventas_tech_db.sql` y luego `m4_consultas_negocio.sql` en SSMS.

### PE5 | Integración de tablas mediante JOINs

**Qué se desarrolla**

Se integran las tablas de `Ventas_Tech_DB` para enriquecer los registros de venta con información de clientes, productos y categorías. También se desarrollan consultas para identificar entidades sin movimiento y comparar resultados por período.

**Para qué sirve**

Permite analizar las ventas con atributos descriptivos del negocio, validar la integridad de las relaciones y preparar una fuente de información más completa para el análisis posterior.

**Contexto de las consultas**

| Consulta | Objetivo | Técnica |
|---|---|---|
| 1 | Obtener información enriquecida de cada venta. | `INNER JOIN` entre ventas, clientes, productos y categorías. |
| 2 | Identificar clientes sin compras. | `LEFT JOIN` + `IS NULL`. |
| 3 | Identificar productos sin ventas. | `LEFT JOIN` + `IS NULL`. |
| 4 | Comparar la facturación semanal. | `UNION ALL` + `GROUP BY`. |

**Resultados y hallazgos**

- La consulta base devuelve 10 registros, uno por cada venta.
- Ninguno de los 5 clientes está sin compras.
- Los 6 productos registran ventas durante el período analizado.
- La categoría Computación concentra el 77% de la facturación: 4,950 de un total de 6,444.
- La semana 2 registra una facturación 22% inferior a la semana 1.

**Criterios y precisiones técnicas**

- `INNER JOIN` conserva registros con coincidencias en las tablas relacionadas.
- `LEFT JOIN` permite identificar registros de la tabla izquierda que no tienen correspondencia en la derecha.
- `UNION ALL` combina resultados sin eliminar duplicados; por ello, las consultas deben producir conjuntos compatibles y controlar la granularidad.
- Se valida que la facturación resultante de los JOINs coincida con la tabla `ventas` y que no existan duplicaciones o pérdidas de registros.
- La consulta 1 funciona como fuente enriquecida para el análisis en Power BI.

**Flujo de ejecución**

Ejecutar `ventas_tech_db.sql`, después `m4_consultas_negocio.sql` y finalmente `m5_consultas_joins.sql`.

### PE6 | ETL: limpieza y transformación de datos

**Qué se desarrolla**

Se implementa un proceso ETL en Power Query utilizando un dataset ampliado proporcionado para el proyecto. Esta etapa trabaja con información de enero de 2025 a septiembre de 2026, distinta de la base inicial de 10 ventas de marzo de 2024.

**Para qué sirve**

Permite preparar datos de mayor volumen para el análisis en Power BI, estandarizando estructuras y valores, tratando duplicados y nulos, y enriqueciendo la tabla de ventas mediante combinaciones.

**Contexto y volumen de datos**

| Tabla | Registros originales | Registros finales |
|---|---:|---:|
| Clientes | 244 | 240 |
| Productos | 47 | 45 |
| Ventas | 4,847 | 4,819 |
| Categorías | 7 | 7 |
| Territorios | 8 | 8 |

**Transformaciones aplicadas**

| Situación identificada | Tratamiento |
|---|---|
| Registros duplicados | Eliminación mediante `Table.Distinct`, utilizando las claves definidas para cada tabla. |
| Nulos en campos de texto | Reemplazo por "Sin dato" cuando corresponde. |
| Nulos en campos numéricos y fechas | Conservación de los valores nulos, sin imputaciones arbitrarias. |
| Valores inconsistentes | Normalización de categorías y conversión de tipos de datos. |
| Enriquecimiento de ventas | `Merge Queries` con combinación Left Outer para incorporar atributos relacionados sin descartar filas de la tabla principal. |

**Criterios y precisiones técnicas**

- Se prioriza preservar los registros y no inventar valores cuando no existe evidencia suficiente para completarlos.
- La combinación Left Outer conserva las filas de la tabla principal aunque no exista coincidencia en la tabla relacionada.
- Se conservan 9 valores nulos en `total_venta`; por ello, los indicadores de facturación pueden estar ligeramente subestimados. *Actualización: en la PE10 estos valores se recalcularon a partir de cantidad, precio y descuento.*
- Los resultados de esta etapa corresponden al dataset ampliado y no deben mezclarse con los resultados de marzo de 2024 de las consultas SQL iniciales.

**Documentación complementaria**

- `Pipeline_ETL_Puma_Astrid.pbix`: archivo de Power BI con el proceso de transformación.
- `Pipeline_ETL_Puma_Astrid.pdf`: documentación de las transformaciones, justificaciones y código M.
- `RetailPro_ETL_Dataset_.xlsx`: dataset utilizado en el proceso.

**Flujo de revisión**

Abrir el archivo Excel para consultar los datos de origen y luego el PBIX para revisar los pasos de transformación en Power Query. El PDF complementa la revisión técnica.

### PE7 | Diseño del dashboard ejecutivo

**Qué se desarrolla**

Se elabora un boceto del dashboard ejecutivo para definir la jerarquía visual, los indicadores y los gráficos necesarios antes de su implementación en Power BI.

**Para qué sirve**

Permite organizar la lectura de los resultados y asegurar que las visualizaciones respondan a una pregunta de negocio concreta, en lugar de limitarse a mostrar métricas aisladas.

**Contexto del análisis**

La pregunta que orienta el diseño es: ¿qué categoría explica la caída del 14% en las ventas de Q3 frente a Q2, considerando que las unidades vendidas se mantienen estables?

**Componentes propuestos**

- KPIs: ventas YTD, ticket promedio, margen bruto y variación interanual.
- Evolución temporal: comparación de ventas y unidades por trimestre.
- Análisis por categoría: comparación de facturación entre Q2 y Q3.
- Detalle comercial: ranking de productos y variación de ventas y unidades.
- Segmentadores: período, canal y región.

**Criterios de diseño y precisiones**

- Se prioriza una lectura progresiva: indicadores generales, factores que explican el comportamiento y detalle por producto.
- El boceto representa la propuesta de organización visual; no debe confundirse con un dashboard final implementado.
- La interpretación de la caída del 14% requiere revisar los datos por categoría y validar que la comparación entre trimestres utilice períodos equivalentes.

**Entregable**

`PE7_Dashboard-RetailPro.png`: boceto del dashboard ejecutivo.

### PE8 | Modelado dimensional y medidas DAX

**Qué se desarrolla**

Se construye el modelo analítico en estrella en Power BI y se crean medidas DAX para calcular indicadores y facilitar el análisis desde distintas dimensiones.

**Para qué sirve**

El modelo dimensional organiza los datos para su exploración y permite que las medidas respondan a filtros de tiempo, clientes, productos y territorios.

**Contexto del modelo**

| Relación | Clave |
|---|---|
| `Dim_Clientes` → `Fact_Ventas` | `id_cliente` |
| `Dim_Productos` → `Fact_Ventas` | `id_producto` |
| `Dim_Categorias` → `Dim_Productos` | Categoría del producto |
| `Dim_Fechas` → `Fact_Ventas` | Fecha de venta |
| `Dim_Territorios` → `Dim_Clientes` | Territorio del cliente |

Las relaciones se configuran como 1:N, activas y con dirección de filtro única, según el diseño documentado en el entregable.

**Medidas DAX desarrolladas**

| Medida | Función utilizada | Propósito |
|---|---|---|
| Total Ventas | `SUM` | Calcular facturación. |
| Ventas Online | `CALCULATE` | Filtrar ventas del canal Online. |
| Ventas YTD | `TOTALYTD` | Calcular ventas acumuladas del año. |
| Ventas LY | `SAMEPERIODLASTYEAR` | Comparar con el período anterior. |
| % Crecimiento Anual | `VAR` + `DIVIDE` | Medir variación interanual. |

**Resultados y validaciones**

- La medida YTD acumula las ventas mes a mes y se reinicia al comenzar el año.
- Ventas LY no devuelve valores para 2025 cuando no existe información de 2024.
- El crecimiento acumulado entre enero y septiembre de 2026 es de 8.06% frente al mismo período de 2025.

**Decisiones y precisiones técnicas**

- Se evita una relación directa entre categorías y ventas porque generaba caminos de filtrado alternativos; la categoría se obtiene a través de productos.
- La interpretación de las medidas temporales depende de la cobertura de la tabla de fechas y de la disponibilidad de períodos comparables.
- Se conservan 9 valores nulos en `total_venta` del proceso ETL, lo que puede afectar los indicadores de facturación. *Actualización: corregido en la PE10 (Total Ventas aumentó en 3,022.80).*

**Documentación complementaria**

- `Puma_Astrid_Checkpoint2.pbix`: modelo dimensional y medidas en Power BI.
- `Puma_Astrid_Checkpoint2.pdf`: documentación del checkpoint y sus decisiones técnicas.

### PE9 | IA aplicada al flujo del proyecto

**Qué se desarrolla**

Se utiliza una herramienta de IA generativa (ChatGPT, versión gratuita) en cuatro tareas del proyecto y se evalúa críticamente cada respuesta: qué se acepta, qué se rechaza y por qué.

**Para qué sirve**

Permite incorporar la IA como apoyo al trabajo del analista sin delegarle el criterio. Cada sugerencia se contrasta con los datos, el contexto del proyecto y el volumen de información disponible.

**Contexto de las tareas**

| Tarea | Qué se pidió a la IA | Insumo |
|---|---|---|
| 1. Optimización SQL | Revisar la consulta base que une ventas, clientes, productos y categorías. | Consulta 1 de la PE5 |
| 2. Generación de insights | Identificar y priorizar 3 hallazgos con criterios de accionabilidad, confiabilidad y facilidad de implementación. | Consultas 1 y 2 de la PE4 |
| 3. README del repositorio | Reorganizar la documentación del repositorio para que sea clara y navegable. | README anterior |
| 4. Reflexión | Evaluar en qué tareas la IA aportó más y dónde fue decisivo el criterio propio. | Tareas 1 a 3 |

**Resultados y decisiones**

- **Tarea 1:** de seis sugerencias se aceptaron cuatro: crear una vista reutilizable, mantener el `INNER JOIN` (verificado: la vista conserva las 10 ventas), quitar el `ORDER BY` de la vista y separar la validación de la visualización. Se incorporó `id_venta` para la trazabilidad. Se rechazó el `CAST` de `total_venta`, porque el tipo decimal ya era correcto.
- **Tarea 2:** las cifras de los hallazgos se verificaron contra la PE4 y son correctas. Sin embargo, con 10 ventas de un solo mes no es posible identificar patrones de comportamiento; esa limitación debía encabezar el análisis y no aparecer como un matiz.
- **Tarea 3:** se aplicaron tres cambios sobre la versión de la IA:

| N.º | Versión de la IA | Versión final | Motivo |
|---|---|---|---|
| 1 | Pre-entregas con explicaciones generales y sin estructura homogénea. | Estructura por etapa: qué se desarrolla, para qué sirve, contexto, resultados, precisiones y ejecución. | Permite identificar rápidamente objetivo, insumos y resultados de cada etapa. |
| 2 | Sección independiente de limitaciones al final. | Limitaciones integradas en cada pre-entrega. | Mantiene cada advertencia junto al proceso al que pertenece. |
| 3 | Incluía datos académicos personales, como la comisión. | Se eliminaron los datos personales innecesarios. | Reduce la exposición de información personal. |

**Criterios y precisiones técnicas**

- **Toda cifra generada por IA se verifica contra la fuente.** Se detectaron dos afirmaciones sin respaldo: la IA expresó los montos en soles ("S/"), una moneda que no figuraba en el contexto, y citó un 77% de facturación de Computación que no se le había proporcionado.
- **La profundidad del análisis debe ser proporcional a los datos.** La IA tiende a producir respuestas extensas; el prompt debe indicar la extensión y el formato esperados.
- **Optimizar con propósito:** no toda mejora técnica se justifica para cualquier volumen. Con 10 ventas, las optimizaciones de rendimiento no son prioritarias.
- La sugerencia de separar pedidos y detalle de pedidos se registra como mejora futura si el volumen de ventas crece.

**Documentación complementaria**

- `Puma_Astrid_PE9.pdf`: prompts utilizados, respuestas completas de la IA, evaluaciones técnicas y reflexión final.

### PE10 | Validación estadística de los KPIs

**Qué se desarrolla**

Se aplican medidas de tendencia central, dispersión y detección de valores atípicos para comprobar si los indicadores del dashboard son representativos. La entrega tiene dos partes: un caso guiado en SQL Server y la validación sobre los datos reales de RetailPro en Power BI con DAX.

**Para qué sirve**

Un dashboard sin validación estadística puede mostrar promedios que no representan a nadie. Esta etapa verifica si el KPI de ticket promedio describe la venta típica, identifica las ventas atípicas y define si son errores de datos o ventas legítimas del negocio.

**Parte 1 — Caso guiado: consistencia de ventas por sucursal (SQL Server)**

Se crea la tabla `ventas_semana` (sucursal, venta) con cinco días de ventas de dos sucursales y se calculan media, rango y desviación estándar muestral.

| Sucursal | Media | Rango | Desviación estándar muestral |
|---|---:|---:|---:|
| Norte | 500.00 | 20.00 | 7.91 |
| Sur | 500.00 | 1,150.00 | 518.41 |

Ambas sucursales venden en promedio 500 dólares, pero Norte es mucho más estable. La media por sí sola no distingue ambos comportamientos; la dispersión sí.

**Parte 2 — Validación de RetailPro (Power BI, DAX)**

Se trabaja sobre `Fact_Ventas` del modelo de la PE8: 4,819 ventas entre enero de 2025 y septiembre de 2026, con una fila por venta (se verificó que el número de filas coincide con el número de `id_venta` distintos).

*Media frente a mediana del ticket*

| Período | Media | Mediana |
|---|---:|---:|
| 2025 | 442.62 | 190.00 |
| 2026 | 438.58 | 180.00 |
| Q3 2026 | 403.71 | 160.00 |
| **Total** | **440.88** | **180.00** |

*Valores atípicos con el método IQR*

| Medida | Resultado |
|---|---:|
| Q1 | 85.00 |
| Q3 | 540.00 |
| IQR | 455.00 |
| Límite inferior | -597.50 |
| Límite superior | 1,222.50 |
| Outliers inferiores | 0 |
| Outliers superiores | 479 |

**Resultados y hallazgos**

- **El KPI de ticket promedio está inflado:** la media es aproximadamente 2.4 veces la mediana. La mitad de las ventas es de 180 dólares o menos, mientras que el promedio es de 440.88.
- **Distribución asimétrica a la derecha:** pocas ventas de alto valor elevan el promedio. El portafolio incluye productos desde 15 hasta 1,900 dólares.
- **479 ventas atípicas (9.9% del total), todas por encima del límite superior:** 476 son de Computación y 3 de Monitores.
- **Son ventas legítimas, no errores:** todas coinciden con la fórmula `cantidad * precio_unitario * (1 - descuento)`. Representan el segmento de ventas de alto valor y no deben eliminarse del análisis.
- **No hay outliers inferiores** porque el límite inferior es negativo y no existen ventas con monto negativo.

**Ajuste al dashboard (boceto de la PE7)**

El KPI de ticket promedio de Q3 muestra 403.71 dólares, cuando la venta típica del trimestre es de 160. Se incorpora la mediana como indicador de venta típica y se conserva la media para proyectar ingresos. Como casi todas las ventas atípicas son de Computación, se refuerza mantener destacada esa categoría en el gráfico de barras.

**Criterios y precisiones técnicas**

- **Calidad de datos previa:** los 9 valores vacíos de `total_venta` se recalcularon en Power Query con `cantidad * precio_unitario * (1 - descuento)`, fórmula verificada contra el resto de las ventas. Se derivaron (no se imputaron con un promedio) porque la información estaba completa en la misma fila. Total Ventas aumentó en 3,022.80.
- Se utiliza `STDEV` (muestral, divide entre n − 1) y no `STDEVP`, porque los cinco días son una muestra de la operación anual.
- Se utiliza `PERCENTILE.INC` en DAX, equivalente a `PERCENTILE_CONT` en SQL.
- Para contar outliers, el límite se guarda en una variable (`VAR`) antes de `FILTER`. Si se usara la medida dentro de `FILTER`, DAX la recalcularía fila por fila y el límite sería incorrecto.
- En SQL Server, `PERCENTILE_CONT` es una función de ventana y requiere `OVER()`.

**Flujo de ejecución**

1. Ejecutar `m10_estadistica_parte1.sql` en SSMS: crea `PE10_DB`, la tabla `ventas_semana` y calcula las medidas de la Parte 1.
2. Abrir `m10_RetailPro_parte2.pbix` para revisar las medidas DAX de la Parte 2 en la tabla `_Medidas`.

**Documentación complementaria**

- `m10_estadistica_parte1.sql`: script de la Parte 1.
- `m10_RetailPro_parte2.pbix`: modelo de Power BI con las medidas estadísticas.
- `PE10_Validacion_Estadistica_Puma_Astrid.pdf`: entregable con tablas, capturas y conclusiones.

---

## 5. Cómo reproducir el proyecto

### Requisitos

- SQL Server Express.
- SQL Server Management Studio (SSMS).
- Power BI Desktop.

### Orden de ejecución de los scripts SQL

| Orden | Archivo | Resultado |
|---|---|---|
| 1 | `ventas_tech_db.sql` | Crea `Ventas_Tech_DB`, sus tablas y los datos iniciales. |
| 2 | `m4_consultas_negocio.sql` | Ejecuta las consultas de análisis comercial. |
| 3 | `m5_consultas_joins.sql` | Ejecuta las consultas de integración y validación. |
| 4 | `m10_estadistica_parte1.sql` | Crea `PE10_DB` y calcula las medidas del caso guiado de la PE10. Es independiente de los anteriores. |

**Advertencia:** `ventas_tech_db.sql` utiliza `DROP TABLE` para reconstruir las tablas. Ejecutarlo elimina las tablas existentes y sus datos. Usarlo únicamente en un entorno de práctica o después de respaldar la información.

### Revisión de los archivos de Power BI

1. Consultar `RetailPro_ETL_Dataset_.xlsx` para revisar el dataset ampliado.
2. Abrir `Pipeline_ETL_Puma_Astrid.pbix` para inspeccionar el proceso ETL.
3. Abrir `Puma_Astrid_Checkpoint2.pbix` para revisar el modelo dimensional y las medidas DAX.
4. Abrir `m10_RetailPro_parte2.pbix` para revisar la validación estadística de los KPIs.
5. Consultar `Puma_Astrid_PE9.pdf` para revisar el uso de IA en el proyecto.
6. Utilizar los PDF asociados como documentación complementaria.

## 6. Hilo conductor del proyecto

El desarrollo conecta las distintas etapas de un flujo de trabajo de Data Analytics:

**Planteamiento del negocio → Modelo relacional → Consultas SQL → Integración de datos → ETL → Modelo dimensional → Medidas DAX → Validación estadística → Análisis y visualización.**

La IA se utiliza de forma transversal como apoyo en la revisión de código, la generación de hallazgos y la documentación, siempre con validación del analista (PE9).

Cada etapa prepara los datos o define los criterios necesarios para la siguiente. La trazabilidad entre fuentes, transformaciones y métricas permite interpretar los resultados considerando su período, cobertura y calidad.

---

**Proyecto:** RetailPro  
**Área:** Data Analytics  
**Herramientas principales:** SQL Server y Power BI  
**Repositorio:** [RetailPro-SQL-DataAnalytics](https://github.com/astridpuma/RetailPro-SQL-DataAnalytics)
