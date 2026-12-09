-- ════════════════════════════════════════════════════
-- Preentrega 5 - Consultas con JOINs para el proyecto
-- Autor: Astrid Puma
-- Curso: 91075 – Data Analytics
-- ════════════════════════════════════════════════════

-- El equipo de análisis de RetailPro necesita una vista única que cruce toda la información del negocio. 
-- Además, el área de CRM quiere saber qué clientes nunca compraron y 
-- el área de producto quiere identificar qué artículos del catálogo no tienen movimiento. 
-- Tu tarea es responder las tres preguntas con JOINs.

-- CONFIGURACIÓN ──────────────────────────────────
USE Ventas_Tech_DB; 
GO

-- Exploración: revisar los datos antes de consultar
SELECT *
FROM ventas;
SELECT *
FROM clientes;
SELECT *
FROM categorias;
SELECT *
FROM productos;

-- CONSULTA 1 ──────────────────────────────────
-- Vista base del proyecto (INNER JOIN)
-- Propósito: Sirve para tener una vista de toda la información del negocio.
-- Une ventas + clientes + productos + categorias

SELECT
	V.fecha_venta,										-- muestra fecha de venta
	C.id_cliente,										-- muestra el PK de la tabla clientes					
	C.nombre						AS nombre_cliente,	-- muestra el nomnbre del cliente
	C.ciudad						AS ciudad_cliente,	-- muestra la ciudad del cliente
	P.nombre_producto,									-- muestra el nombre del producto vendido
	CAT.nombre_categoria,								-- muestra el nombre de la categoría del producto
	V.cantidad,											-- muestra la cantidad de producto vendido
	V.precio_unitario,									-- muestra el precio unitario del producto vendido
	(V.cantidad*V.precio_unitario)	AS total_venta		-- muestra el total de venta 
FROM ventas V
INNER JOIN clientes C
	ON V.id_cliente = C.id_cliente
INNER JOIN productos P
	ON V.id_producto = P.id_producto
INNER JOIN categorias CAT
	ON P.id_categoria = CAT.id_categoria
ORDER BY total_venta DESC;

SELECT -- total facturado para hallazgo
	SUM(cantidad*precio_unitario)	AS total_facturado
FROM ventas;

-- Hallazgo: Los 2 registros con mayor total de venta compraron la laptop Pro 15.
-- Del total facturado de esta muestra: 6444.00, la categoría Computación concentra 77% (4950.00) de la facturación.

-- CONSULTA 2 ──────────────────────────────────
-- Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
	C.id_cliente,		-- muestra el id del cliente
	C.nombre,			-- muestra el nombre del cliente
	C.email,			-- muestra el email del cliente
	C.fecha_registro	-- muestra la fecha de registro del cliente
FROM Clientes C
LEFT JOIN Ventas V
	ON C.id_cliente = V.id_cliente
WHERE V.id_venta IS NULL; -- clientes sin ventas, por lo que no existe un id_venta.

-- Hallazgo: 0 de 5 clientes registrados nunca compraron: toda la base está activada.
-- Para CRM, el foco no es reactivar sino aumentar la recompra (todos compraron 2 veces)
-- y captar nuevos leads para ampliar el embudo de conversión el resto del mes.

-- CONSULTA 3 ──────────────────────────────────
-- Productos sin ventas (LEFT JOIN)
-- Propósito: detectar qué artículos del catálogo no tienen movimiento, para colocarlos en oferta.
SELECT
	P.id_producto,			-- muestra id del producto
	P.nombre_producto,		-- muestra nombre del producto
	CAT.nombre_categoria,	-- muestra nombre de la categoría
	P.precio				-- muestra el precio del producto
FROM productos P 
LEFT JOIN ventas V 
	ON P.id_producto = V.id_producto 
LEFT JOIN categorias CAT -- para devoler el nombre de la categoría
	ON P.id_categoria = CAT.id_categoria 
WHERE V.id_venta IS NULL; -- productos sin ventas, por lo que no existe un id_venta.

-- Hallazgo: 0 de 6 productos del catálogo están sin ventas: el catálogo completo rota.
-- Para el área de producto, con un solo mes de datos no se puede evaluar todavía la tendencia.
-- Conviene seguir acumulando información para identificar patrones de compra, 
-- para definir el catálogo de productos a mantener o cambiar en el siguiente pedido.

-- CONSULTA 4 ──────────────────────────────────
-- Consolidado por semana (UNION ALL)
-- Propósito: Evaluar la variación de ventas de manera semanal, para medir la evolución de la cuota mensual del equipo comercial.

SELECT -- fechas del período
	MIN(fecha_venta)	AS inicio_periodo,
	MAX(fecha_venta)	AS corte_periodo
FROM ventas;

-- Grupo SEMANA 1: ventas realizadas entre el lunes 4 al domingo 10 de marzo del 2024
-- Grupo SEMANA 2: ventas realizadas entre el lunes 11 al domingo 17 de marzo del 2024


SELECT -- Consulta que opera con el resultado de UNION ALL para brindar el total por SEMANA 1 y SEMANA 2	
periodo,					-- muestra si es 'SEMANA 1' o 'SEMANA 2'
SUM(total) AS total_periodo -- muestra el total facturado del período
FROM (
    SELECT -- consulta para etiquetar a las ventas de 'SEMANA 1'
		fecha_venta, 
		cantidad * precio_unitario AS total,
		'SEMANA 1' AS periodo
    FROM ventas 
	WHERE fecha_venta BETWEEN '2024-03-04' AND '2024-03-10'

    UNION ALL -- Unión de ambas consultas

    SELECT -- consulta para etiquetar a las ventas de 'SEMANA 2'
		fecha_venta, 
		cantidad * precio_unitario AS total,
		'SEMANA 2' AS periodo
    FROM ventas 
	WHERE fecha_venta BETWEEN '2024-03-11' AND '2024-03-17'

) AS consolidado
GROUP BY periodo; 


-- Hallazgo: En comparación con la SEMANA 1 (3620.00), 
-- la SEMANA 2 (2824.00) presenta una disminución del 22% en ventas. 
-- La diferencia se explica principalmente por una venta de 2 laptops en la semana 1: 
-- con 10 ventas, no es evidencia de una tendencia a la baja.
