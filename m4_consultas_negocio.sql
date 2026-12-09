-- ══════════════════════════════════════════
-- Preentrega 4 - Consultas SQL de negocio
-- Autor: Astrid Puma
-- Curso: 91075 – Data Analytics
-- ══════════════════════════════════════════

-- CONFIGURACIÓN
USE Ventas_Tech_DB; 
GO

-- Exploración: revisar los datos antes de consultar
SELECT *
FROM ventas;

-- CONSULTA 1
-- Resumen ejecutivo mensual

SELECT
	MONTH(fecha_venta)					AS mes, --agrupar por mes, todas las ventas son de marzo, entonces saldrá 3
	SUM(cantidad * precio_unitario)		AS total_facturado, -- total facturado en el mes
	COUNT(*)							AS cantidad_pedidos, -- cantidad de pedidos en el mes
	AVG(cantidad * precio_unitario)		AS ticket_promedio -- ticket promedio en el mes
FROM ventas 
GROUP BY MONTH(fecha_venta) -- agrupar por mes
ORDER BY mes; -- ordenado por mes

-- CONSULTA 2
-- Ranking de productos

SELECT TOP 5 --top 5 de id_producto por total facturado
	id_producto,
	SUM(cantidad)					AS unidades_vendidas,
	SUM(cantidad*precio_unitario)	AS total_generado
FROM ventas
GROUP BY id_producto --agrupa por id_producto
ORDER BY total_generado DESC; --genera el orden por el total de maneras descendente

-- CONSULTA 3
-- Clientes recurrentes

SELECT
	id_cliente,
	COUNT(*)						AS cantidad_pedidos,
	SUM(cantidad*precio_unitario)	AS total_gastado
FROM ventas
GROUP BY id_cliente -- información agrupada por cliente
HAVING COUNT(*) > 1 -- clientes que hayan realizado más de un pedido
ORDER BY total_gastado DESC; --genera el orden por el total de maneras descendente

-- CONSULTA 4
-- Productos por encima/debajo del promedio

	WITH facturado_por_producto AS
	(SELECT 
		id_producto,
		SUM(cantidad * precio_unitario)		AS total_facturado -- total facturado por id_producto
	FROM ventas
	GROUP BY id_producto
	)
	SELECT
		id_producto,
		total_facturado,
		CASE --subconsulta
			WHEN total_facturado > (SELECT AVG(total_facturado) from facturado_por_producto) THEN 'Por encima'
			ELSE 'Por debajo'
		END AS etiqueta
	FROM facturado_por_producto
	ORDER BY total_facturado DESC;


-- Bloque de cierre

-- HALLAZGO 1
-- El producto 1 concentra el 56% de la facturación de marzo (facturación total marzo = 6444.00),
-- más que los otros cinco productos juntos. Es una dependencia alta, si sus ventas bajan,
-- la facturación total cae.

-- HALLAZGO 2
-- En el ranking por facturación, el producto 2 es el que más unidades vende (13), y uno de los que menos factura (364.00).
-- Por lo que es un producto que vende volumen pero a un precio bajo, beneficiaría saber si es rentable
-- utilizando su costo, que hoy no está en la base, para ver si el margen compensa el precio bajo.

-- HALLAZGO 3
-- Todos los clientes compraron 2 veces, pero los clientes 1 y 5 gastaron mucho más
-- (2 640 y 2 100, frente a 510–674 del resto). Ambos compraron el producto 1 y, en esta
-- muestra, también se llevaron un complemento (auriculares o monitor). Se recomienda
-- explorar la venta cruzada de complementos para quienes compran el producto 1, y validarla
-- con más datos antes de escalarla.