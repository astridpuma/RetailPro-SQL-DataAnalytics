# PE3: Script SQL para esquema normalizado y datos iniciales
## Ventas_Tech_DB — Modelo relacional normalizado (3NF) en SQL Server

Pre-entrega 3 del curso de Data Analytics (Coderhouse). Creación del modelo de datos de **TechStore** (caso ficticio), una cadena de tiendas de tecnología: estructura, relaciones, carga inicial y validación. El script es autónomo: crea la base `Ventas_Tech_DB` si no existe, así que puede ejecutarse desde cero en cualquier instancia de SQL Server.

### 🗺️ Modelo de datos

    categorias (1) ──── (N) productos (1) ──── (N) ventas (N) ──── (1) clientes

| Tabla | Tipo | Una fila por… |
|---|---|---|
| `categorias` | Dimensión | Categoría de producto |
| `clientes` | Dimensión | Cliente |
| `productos` | Dimensión | Producto (con FK a su categoría) |
| `ventas` | **Hechos** | Transacción de venta (FK a cliente y producto) |

**¿Por qué una tabla `categorias` aparte?** Para no repetir el nombre de la categoría como texto en cada producto. Así cada dato vive en un solo lugar y el modelo cumple la **tercera forma normal (3NF)**.

### ⚙️ Estructura del script `ventas_tech_db.sql`

| Sección | Qué hace | Sublenguaje |
|---|---|---|
| Configuración | Crea la base si no existe y se posiciona en ella (`USE`) | — |
| 1. DROP | Elimina las tablas en **orden inverso a las dependencias** (primero `ventas`, al final `categorias`), para no violar las FK | DDL |
| 2. CREATE | Crea las tablas **padre antes que las hijas**, con PK, FK, `UNIQUE`, `DEFAULT` y `NOT NULL` | DDL |
| 3. INSERT | Carga 25 registros con las columnas explícitas | DML |
| 4. VALIDACIÓN | Un `SELECT *` por tabla para confirmar la carga | DML |

El script es **repetible**: se puede ejecutar las veces que se quiera sin errores.

### 🧠 Decisiones de diseño
- **`DECIMAL(10,2)` para `precio` y `precio_unitario`:** el dinero necesita precisión exacta. FLOAT guarda aproximaciones que generan diferencias de centavos al sumar miles de ventas.
- **`INT` para `stock` y `cantidad`:** son variables discretas; los productos se venden en unidades enteras.
- **`UNIQUE` en `email`:** evita clientes duplicados con el mismo correo.
- **`BIT` con `DEFAULT 1` en `activo`:** estado booleano; todo producto nuevo nace activo.
- **`DEFAULT 0` en `stock`:** si no se informa el stock, se asume cero y no un valor desconocido.
- **`precio_unitario` también en `ventas`:** guarda el precio *al momento de la venta*, aunque el precio del producto cambie después.
- **Columnas explícitas en cada `INSERT`:** si mañana se agrega una columna a la tabla, el script sigue funcionando.

### ✅ Validación

| Tabla | Filas esperadas | Filas obtenidas |
|---|---|---|
| categorias | 4 | 4 |
| clientes | 5 | 5 |
| productos | 6 | 6 |
| ventas | 10 | 10 |

### ▶️ Cómo ejecutarlo
Abrir `ventas_tech_db.sql` en SSMS (SQL Server Express) y ejecutarlo completo.

### 🛠️ Herramientas
SQL Server Express · SSMS · T-SQL (DDL y DML) · Modelado relacional (3NF)
