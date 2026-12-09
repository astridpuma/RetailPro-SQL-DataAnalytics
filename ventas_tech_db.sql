-- ══════════════════════════════════════════
-- Preentrega 3 - Script SQL para esquema normalizado y datos iniciales
-- Autor: Astrid Puma
-- Curso: 91075 – Data Analytics
-- ══════════════════════════════════════════

-- CONFIGURACIÓN
IF DB_ID('Ventas_Tech_DB') IS NULL CREATE DATABASE Ventas_Tech_DB
GO
USE Ventas_Tech_DB; 
GO

-- ── SECCIÓN DDL ──────────────────────────

-- Seccion 1
-- DROP TABLE

DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS categorias;

-- Seccion 2
-- CREATE TABLES

--Tabla categorias
CREATE TABLE categorias(
id_categoria INT NOT NULL PRIMARY KEY, --Identificador único, se usa número entero porque es un PK
nombre_categoria VARCHAR(50) NOT NULL, --Categoria del producto, se usa varchar porque es un texto con número limitado de caracteres 
descripcion VARCHAR(200) --Descripcion del producto, se usa varchar porque es un texto con número limitado de caracteres, puede ser NULL
);

--Tabla clientes
CREATE TABLE clientes(
id_cliente INT NOT NULL PRIMARY KEY, --Identificador único, se usa número entero porque es un PK
nombre VARCHAR(100) NOT NULL, --Nombre del cliente, se usa varchar porque es un texto con número limitado de caracteres 
email VARCHAR(100) UNIQUE, --Correo electrónico del cliente, se usa varchar porque es un texto con número limitado de caracteres, puede ser NULL
							--UNIQUE evita que se guarden correos duplicados
ciudad VARCHAR(50), --Ciudad del cliente, se usa varchar porque es un texto con número limitado de caracteres, puede ser NULL
fecha_registro DATE NOT NULL --Fecha de ingreso al sistema de registro, se usa DATE porque solo es suficiente con la fecha para este análisis
);

--Tabla productos
CREATE TABLE productos(
id_producto INT NOT NULL PRIMARY KEY, --Identificador único, se usa número entero porque es un PK
nombre_producto VARCHAR(100) NOT NULL, --Nombre del producto, se usa varchar porque es un texto con número limitado de caracteres
id_categoria INT, --relacion: categorias (1) ──── (N) productos 
	FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria), --crear una relación con la foreign key
precio DECIMAL(10,2) NOT NULL, --Precio de venta, se usa DECIMAL porque el precio es un dato exacto
stock INT DEFAULT 0, -- stock en el inventario, se usa INT porque este inventario se cuenta en unidades enteras, en caso de que no tenga ningún dato por DEFAULT coloca 0
activo BIT DEFAULT 1 -- estado en el inventario, se usa BIT para poder utilizar lógica booleana, donde 1=Activo 0=Inactivo
);

--Tabla ventas
CREATE TABLE ventas(
id_venta INT NOT NULL PRIMARY KEY, --Identificador único, se usa número entero porque es un PK
id_cliente INT,	 -- relacion: ventas (N) ──── (1) clientes
	FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente), --crear una relación con la foreign key
id_producto INT, -- relacion: productos (1) ──── (N) ventas
	FOREIGN KEY (id_producto) REFERENCES productos (id_producto), --crear una relación con la foreign key
cantidad INT NOT NULL, --cantidad de unidades vendidas, se usa INT porque este dato se cuenta en unidades enteras
precio_unitario DECIMAL(10,2) NOT NULL, --Precio unitario de venta, se usa DECIMAL porque el precio es un dato exacto
fecha_venta DATE NOT NULL --Fecha de venta, se usa DATE porque solo es suficiente con la fecha para este análisis
);

-- ── SECCIÓN DML ──────────────────────────

-- Seccion 3
-- INSERT DATA

-- categorias — 4 registros
INSERT INTO categorias (id_categoria, nombre_categoria, descripcion) 
VALUES
  (1, 'Computación',    'Laptops, PCs y monitores'),
  (2, 'Accesorios',     'Periféricos y complementos'),
  (3, 'Audio',          'Auriculares y parlantes'),
  (4, 'Almacenamiento', 'Discos y memorias');

-- clientes — 5 registros
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) 
VALUES
  (1, 'María López',  'maria@mail.com',  'Buenos Aires', '2024-01-05'),
  (2, 'Carlos Ruiz',  'carlos@mail.com', 'Córdoba',      '2024-01-10'),
  (3, 'Ana Gómez',    'ana@mail.com',    'Rosario',      '2024-02-01'),
  (4, 'Pedro Sanz',   'pedro@mail.com',  'Mendoza',      '2024-02-15'),
  (5, 'Laura Torres', 'laura@mail.com',  'Tucumán',      '2024-03-01');

-- productos — 6 registros
INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) 
VALUES
  (1, 'Laptop Pro 15',      1, 1200.00, 15, 1),
  (2, 'Mouse Inalámbrico',  2,   28.00, 80, 1),
  (3, 'Monitor 4K 27',      1,  450.00, 12, 1),
  (4, 'Auriculares BT Pro', 3,  120.00, 35, 1),
  (5, 'SSD Externo 1TB',    4,  130.00, 18, 1),
  (6, 'Teclado Mecánico',   2,   95.00, 40, 1);

-- ventas — 10 registros
INSERT INTO ventas (id_venta, id_cliente, id_producto, cantidad, precio_unitario, fecha_venta) VALUES
  ( 1, 1, 1, 2, 1200.00, '2024-03-05'),
  ( 2, 2, 2, 5,   28.00, '2024-03-06'),
  ( 3, 3, 3, 1,  450.00, '2024-03-07'),
  ( 4, 1, 4, 2,  120.00, '2024-03-08'),
  ( 5, 4, 5, 3,  130.00, '2024-03-10'),
  ( 6, 2, 6, 4,   95.00, '2024-03-11'),
  ( 7, 5, 1, 1, 1200.00, '2024-03-12'),
  ( 8, 3, 2, 8,   28.00, '2024-03-13'),
  ( 9, 4, 4, 1,  120.00, '2024-03-14'),
  (10, 5, 3, 2,  450.00, '2024-03-15');

-- Seccion 4
-- VALIDACION
SELECT * FROM categorias;   -- esperado: 4 filas
SELECT * FROM clientes;     -- esperado: 5 filas
SELECT * FROM productos;    -- esperado: 6 filas
SELECT * FROM ventas;       -- esperado: 10 filas
