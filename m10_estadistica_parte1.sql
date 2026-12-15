-- ══════════════════════════════════════════
-- Preentrega 10 - Validación estadística del proyecto (y Dashboards en Power BI Service)
-- Autor: Astrid Puma
-- Curso: 91075 – Data Analytics
-- ══════════════════════════════════════════

-- CONFIGURACIÓN
IF DB_ID('PE10_DB') IS NULL CREATE DATABASE PE10_DB
GO
USE PE10_DB; 
GO

-- ── SECCIÓN DDL ──────────────────────────
-- DROP TABLE
DROP TABLE IF EXISTS ventas_semana;

-- CREATE TABLE
--Tabla ventas
CREATE TABLE ventas_semana(
id_venta INT NOT NULL PRIMARY KEY IDENTITY(1,1), --Identificador único, se usa número entero porque es un PK, además el ID cuenta ventas una por una (es discreto, no hay venta 2,5).
venta DECIMAL(10,2) NOT NULL, --Monto de venta, se usa DECIMAL porque el monto es un dato exacto
sucursal VARCHAR(10) NOT NULL --Nombre de la sucursal donde se realizó la venta
); 

-- ── SECCIÓN DML ──────────────────────────
-- INSERT DATA
INSERT INTO ventas_semana(venta,sucursal)
VALUES
	(500,'Norte'),
	(510,'Norte'),
	(490,'Norte'),
	(505,'Norte'),
	(495,'Norte'),
	(100,'Sur'),
	(900,'Sur'),
	(50,'Sur'),
	(1200,'Sur'),
	(250,'Sur');

-- CONSULTA 1
-- MEDIA Y RANGO
SELECT
  sucursal,
  AVG(venta)              AS media,
  MAX(venta) - MIN(venta) AS rango
FROM ventas_semana
GROUP BY sucursal;

-- CONSULTA 2
-- DESVIACION ESTANDAR 
SELECT
  sucursal,
  STDEV(venta) AS desvio_muestral
FROM ventas_semana
GROUP BY sucursal;

-- STDEV, muestral (n-1) :  se usa cuando los datos son una parte de algo más grande y se quiere sacar conclusiones sobre el todo
-- STDEVP, poblacional (n) : se usa cuando los datos son todo lo que es de interés analizar

-- En este ejercicio asumí que son una muestra de la operación anual


-- CONSULTA 3 - NO SOLICITADO EN ESTA PARTE
-- PERCENTILES
SELECT DISTINCT
  sucursal,
  PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY venta)
      OVER (PARTITION BY sucursal)					AS mediana
FROM ventas_semana;

-- CONSULTA 4a - NO SOLICITADO EN ESTA PARTE
-- CUARTILES, IQR Y LÍMITES PARA DETECTAR OUTLIERS (por sucursal)
WITH cuartiles AS (
  SELECT DISTINCT
    sucursal,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY venta)
        OVER (PARTITION BY sucursal) AS q1,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY venta)
        OVER (PARTITION BY sucursal) AS q3
  FROM ventas_semana
)
SELECT
  sucursal,
  q1,
  q3,
  (q3 - q1)            AS iqr, -- Interquartile Range
  q1 - 1.5 * (q3 - q1) AS limite_inferior,
  q3 + 1.5 * (q3 - q1) AS limite_superior
FROM cuartiles;

-- CONSULTA 4b - NO SOLICITADO EN ESTA PARTE
-- VENTAS QUE SON OUTLIERS SEGÚN EL MÉTODO IQR
WITH cuartiles AS (
  SELECT DISTINCT
    sucursal,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY venta)
        OVER (PARTITION BY sucursal) AS q1,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY venta)
        OVER (PARTITION BY sucursal) AS q3
  FROM ventas_semana
)
SELECT v.id_venta, v.sucursal, v.venta
FROM ventas_semana AS v
INNER JOIN cuartiles AS c
    ON v.sucursal = c.sucursal
WHERE v.venta < c.q1 - 1.5 * (c.q3 - c.q1)
   OR v.venta > c.q3 + 1.5 * (c.q3 - c.q1);