-- PARTE 1: EXPLORACIÓN Y ESCALAMIENTO DE LA SERIE DE TIEMPO
-- =================================================

-- Usaremos la tabla "serie" (serie de tiempo con 1 feature)
-- y supondremos que queremos entrenar un modelo que tome
-- 3 registros consecutivos y prediga el registro número
-- 4. La idea es usar SQL para preparar este set de datos

-- Paso 0: realizar manejo de datos faltantes, de valores extremos
--         y de registros repetidos. En este caso la tabla es "ideal"

-- Paso 1: exploración inicial de la serie de tiempo
SELECT * FROM serie;

-- La serie contiene 16 registros y las columnas "datetime" y "feature_1"
-- Los valores de la serie oscilan entre 10.1 y 11.6

-- Paso 2: realizar el escalamiento de los datos y almacenar los mínimos
-- y máximos calculados durante el escalamiento

-- Crear y almacenar tabla "escalamiento_1f"
CREATE TABLE escalamiento_1f AS
WITH escalamiento AS (
    SELECT
        MIN(feature_1) AS min_f1, MAX(feature_1) as max_f1
    FROM serie
)
SELECT * FROM escalamiento;

SELECT * FROM escalamiento_1f;

-- Crear tabla "serie_esc" y almacenar en esta el resultado
-- del escalamiento de la tabla original ("serie_1f")

-- Crear la tabla
CREATE TABLE serie_esc AS SELECT * FROM serie;

-- Escalar y actualizar la tabla anterior
WITH escalamiento AS (
    SELECT
        MIN(feature_1) AS min_f1, MAX(feature_1) as max_f1
    FROM serie
)
UPDATE serie_esc
SET
    feature_1 = 2*(feature_1-min_f1)/(max_f1-min_f1)-1
FROM escalamiento;

SELECT * FROM serie_esc;

-- PARTE 2: CREACIÓN DEL SET DE DATOS PARA EL MODELO DE MACHINE LEARNING
-- =================================================

SELECT
    -- Generar "lags" de 3, 2 y 1
    LAG(st.feature_1, 3) OVER (ORDER BY st.datetime) AS f1_l3,
    LAG(st.feature_1, 2) OVER (ORDER BY st.datetime) AS f1_l2,
    LAG(st.feature_1, 1) OVER (ORDER BY st.datetime) AS f1_l1,

    -- Y el valor actual será el valor a predecir ("target")
    st.feature_1 AS target
FROM serie_esc st;

-- En el caso anterior las tres primeras filas tienen datos incompletos.
-- Esto se debe a que para los instantes de tiempo 1, 2 y 3 no tendremos
-- aún 3 datos históricos para generar esta nueva predicción.

-- Modifiquemos la consulta anterior para que no se incluyan las
-- filas incompletas
SELECT * 
FROM (
    SELECT
        -- Generar "lags" de 3, 2 y 1
        LAG(st.feature_1, 3) OVER (ORDER BY st.datetime) AS f1_l3,
        LAG(st.feature_1, 2) OVER (ORDER BY st.datetime) AS f1_l2,
        LAG(st.feature_1, 1) OVER (ORDER BY st.datetime) AS f1_l1,
        
        -- Y el valor actual será el valor a predecir ("target")
        st.feature_1 AS target
    
    FROM serie_esc st
)
WHERE f1_l3 IS NOT NULL;

SELECT * FROM serie_esc;

-- Y por último guardemos la nueva tabla generada con la consulta anterior
CREATE TABLE dataset_pronosticos AS
SELECT * 
FROM (
    SELECT
        -- Generar "lags" de 3, 2 y 1
        LAG(st.feature_1, 3) OVER (ORDER BY st.datetime) AS f1_l3,
        LAG(st.feature_1, 2) OVER (ORDER BY st.datetime) AS f1_l2,
        LAG(st.feature_1, 1) OVER (ORDER BY st.datetime) AS f1_l1,
        
        -- Y el valor actual será el valor a predecir ("target")
        st.feature_1 AS target
    
    FROM serie_esc st
)
WHERE f1_l3 IS NOT NULL;

SELECT * FROM dataset_pronosticos;

-- Limitaciones del enfoque anterior:
-- - Generalmente, cuando construir un modelo de ML no sabemos con antelación
--   la cantidad de instantes de tiempo de entrada/salida más adecuada
--   para generar predicciones. El código anterior es estático: si queremos
--   cambiar estos tamaños de entrada y salida tendremos que modificar el código
-- - Para tamaños de entrada/salida relativamente grandes tendremos un
--   código relativamente extenso

