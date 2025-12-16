-- PARTE 1 - DETECCIÓN DE VALORES EXTREMOS EN VARIABLES NUMÉRICAS
-- =================================================

-- Nos conectamos primero a la base de datos "limpieza_db"
psql -U postgres -d limpieza_db

-- La detección de valores extremos en variables numéricas se puede hacer
-- usando el método de Tukey (Lección 10 curso "Series de Tiempo: pre-procesamiento")
-- o el método z-score (Lección 11 curso "Series de Tiempo: pre-procesamiento")
-- Se recomienda el método de Tukey pues es menos sensible a valores extremos

-- Ejemplo 1: detección con el método de Tukey

-- El método de Tukey requiere:
-- 1. Calcular el percentil 25 (cuartil 1, Q1)
-- 2. Calcular el percentil 75 (cuartil 3, Q3)
-- 3. Calcular el rango intercuartiles (IQR = Q3-Q1)
-- 4. Marcar como "outliers" los valores por debajo de Q1 - 1.5*IQR
--    o por encima de Q1 + 1.5*IQR
-- Comencemos implementando una "Common Table Expression" para
-- calcular los cuartiles 1 y 2 de la variable numérica
WITH q1_q3_edad AS (
    SELECT
        -- Percentil 25. Se usa "WITHIN GROUP" para generar agregaciones sobre
        -- la variable numérica ordenada
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY edad) AS q1_edad,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY edad) AS q3_edad
    FROM inversionistas
)
-- Y veamos el resultado que arroja esta CTE
SELECT * FROM q1_q3_edad;

-- Y creemos un CTE similar al anterior pero para la variable "monto"
WITH q1_q3_monto AS (
    SELECT
        -- Percentil 25. Se usa "WITHIN GROUP" para generar agregaciones sobre
        -- la variable numérica ordenada
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY monto) AS q1_monto,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY monto) AS q3_monto
    FROM inversionistas
)
-- Y veamos el resultado que arroja esta CTE
SELECT * FROM q1_q3_monto;

-- Muy bien. Ahora la idea es usar estas dos CTEs y crear una consulta donde:
-- 1. Seleccionemos id, edad y monto
-- 2. Por cada variable usemos "CASE" para determinar si la variable está por debajo
--    de Q1 - 1.5*IQR o por encima de Q3 + 1.5*IQR y si es así la etiquetamos como
--    "NULL". De lo contrario dejamos el valor tal cual

-- Combinemos las 2 CTEs creadas anteriormente en una sola
WITH q1_q3 AS (
    SELECT
        -- Cuartiles 1 y 3 variable edad
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY edad) AS q1_edad,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY edad) AS q3_edad,
        -- Cuartiles 1 y 3 variable monto
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY monto) AS q1_monto,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY monto) AS q3_monto
    FROM inversionistas
)
-- Consulta para detectar outliers en la edad
SELECT id, nombre, edad, 
    -- Consulta para detectar outliers en edad
    CASE
        WHEN edad < q1_edad - 1.5*(q3_edad-q1_edad) OR edad > q3_edad + 1.5*(q3_edad-q1_edad)
        THEN 10000
        ELSE edad
    END AS edad_outliers,
    monto, 
    -- Consulta para detectar outliers en la edad
    -- Consulta para detectar outliers en monto
    CASE
        WHEN monto < q1_monto - 1.5*(q3_monto-q1_monto) OR monto > q3_monto + 1.5*(q3_monto-q1_monto)
        THEN 10000
        ELSE monto
    END AS monto_outliers
FROM inversionistas, q1_q3;

-- PARTE 2 - MANEJO DE VALORES EXTREMOS EN VARIABLES NUMÉRICAS
-- =================================================

-- La forma más sencilla de realizar el manejo de valores extremos es
-- 1. Realizar la detección
-- 2. Marcar los valores extremos como "faltantes"
-- 3. Aplicar alguna de las técnicas vistas en la lección anterior
--    para el manejo de datos faltantes (eliminación o imputación)

-- Modifiquemos ligeramente la consulta anterior para:
-- - Retornar únicamente id, nombre, edad, monto
-- - Y retornar sólo aquellas filas con registros completos (IS NOT NULL)
--   y que NO sean outliers

WITH q1_q3 AS (
    SELECT
        -- Cuartiles 1 y 3 variable edad
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY edad) AS q1_edad,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY edad) AS q3_edad,
        -- Cuartiles 1 y 3 variable monto
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY monto) AS q1_monto,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY monto) AS q3_monto
    FROM inversionistas
)
-- Consulta para devolver solo los valores que no son outliers
SELECT id, nombre, edad, monto
FROM inversionistas, q1_q3
WHERE
    -- Eliminar los datos faltantes
    edad IS NOT NULL AND monto IS NOT NULL
    -- Filtrar los outliers de la edad
    AND edad >= q1_edad - 1.5*(q3_edad - q1_edad) 
    AND edad <= q3_edad + 1.5*(q3_edad - q1_edad)
    -- Filtrar los outliers del monto
    AND monto >= q1_monto - 1.5*(q3_monto - q1_monto) 
    AND monto <= q3_monto + 1.5*(q3_monto - q1_monto);

-- Y para poder comparar mostremos la tabla original
SELECT id, nombre, edad, monto FROM inversionistas;

-- PARTE 3 - DETECCIÓN Y MANEJO DE VALORES EXTREMOS EN VARIABLES CATEGÓRICAS
-- =================================================

-- En las variables categóricas en ocasiones el "outlier" puede
-- referirse a la categoría minoritaria (aunque esto no siempre es cierto)

-- Realicemos la detección asumiendo que el "outlier" es precisamente la
-- categoría minoritaria

-- CTE para determinar la categoría menos frecuente
WITH menos_frec AS (
    SELECT categoria
    FROM inversionistas
    WHERE categoria IS NOT NULL
    GROUP BY categoria
    ORDER BY COUNT(*)
    LIMIT 1
)
SELECT * FROM menos_frec;

-- Ahora usemos el anterior CTE para marcar los outliers
WITH menos_frec AS (
    SELECT categoria
    FROM inversionistas
    WHERE categoria IS NOT NULL
    GROUP BY categoria
    ORDER BY COUNT(*) ASC
    LIMIT 1
)
SELECT id, nombre, categoria,
    CASE
        WHEN categoria = (SELECT categoria FROM menos_frec) THEN 'Outlier'
        ELSE categoria
    END AS categoria_outlier
FROM inversionistas;

-- Y para realizar el manejo por eliminación podemos realizar una ligera modificación al query anterior
-- CTE
WITH menos_frec AS (
    SELECT categoria
    FROM inversionistas
    WHERE categoria IS NOT NULL
    GROUP BY categoria
    ORDER BY COUNT(*) ASC
    LIMIT 1
)
SELECT id, nombre, categoria
FROM inversionistas
WHERE
    -- Filtrado valores faltantes
    categoria IS NOT NULL AND
    -- Filtrado valores categóricos extremos
    categoria != (SELECT categoria FROM menos_frec);

-- Y mostrar la tabla original (únicamente id, nombre y categoría)
SELECT id, nombre, categoria
FROM inversionistas;