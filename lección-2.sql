-- PARTE 1 - DETECCIÓN DE VALORES FALTANTES
-- =================================================

-- Nos conectamos primero a la base de datos "limpieza_db"
psql -U postgres -d limpieza_db

-- Una celda con datos faltantes se marca como "NULL"
-- en SQL. Así que podemos realizar la detección usando
-- WHERE, tanto para variables numéricas como categóricas

-- Veamos el contenido de la tabla "inversionistas"
SELECT * FROM inversionistas;

-- Las variables numéricas son "edad" y "monto" mientras que la
-- única variable categórica es "categoria"
\d inversionistas

-- Ejemplo 1: detectemos los valores faltantes en las variables
-- numéricas
SELECT *
FROM inversionistas
WHERE edad IS NULL OR monto IS NULL;

-- Ejemplo 2: detectemos valores faltantes en las variables
-- categóricas
SELECT *
FROM inversionistas
WHERE categoria IS NULL;

-- Ejemplo 3: y podemos combinar lo anterior en una única consulta
-- para detectar todas las filas con datos faltantes (sean numéricos o
-- categóricos)
SELECT *
FROM inversionistas
WHERE edad IS NULL OR monto IS NULL OR categoria IS NULL;

-- PARTE 2 - MANEJO DE VALORES FALTANTES
-- =================================================

-- Una vez detectados los valores faltantes podemos realizar el manejo.
-- Este manejo depende del tipo de variable que tengamos (numérica o categórica)
-- y SQL posee algunas herramientas básicas para este manejo:

-- Ejemplo 1: eliminar el registro (para variables numéricas o categóricas)
-- En este caso podemos simplemente repetir la consulta anterior pero cambiando
-- "IS NULL" por "IS NOT NULL" y "OR" por "AND" para preservar únicamente registros (filas) que
-- estén completos
SELECT *
FROM inversionistas
WHERE edad IS NOT NULL AND monto IS NOT NULL AND categoria IS NOT NULL;

-- Ejemplo 2: si la variable es numérica podemos realizar imputación por la media
SELECT id, nombre, edad, 
    -- Edad: imputar con la media los datos faltantes o retornar el registro existente
    CASE
        WHEN edad IS NULL THEN (SELECT AVG(edad) FROM inversionistas WHERE edad IS NOT NULL)
        ELSE edad
    END AS edad_imput,
    -- Continuar con SELECT
    monto, 
    -- Monto: imputar con la media los datos faltantes o retornar el registro existente
    CASE
        WHEN monto IS NULL THEN (SELECT AVG(monto) FROM inversionistas WHERE monto IS NOT NULL)
        ELSE monto
    END AS monto_imput
FROM inversionistas;
-- Y recordemos que la imputación por la media (lección 6 curso "Series de Tiempo: pre-procesamiento")
-- es sensible a la presencia de "outliers". Así que primero deberíamos manejar los "outliers"
-- y luego sí imputar. Esto lo veremos en la próxima lección

-- Ejemplo 3: si la variable es categórica podemos realizar imputación por el valor más
-- frecuente
SELECT id, nombre, categoria, 
    -- Categoría: imputar con la categoría más frecuente
    CASE
        WHEN categoria IS NULL THEN (
            SELECT categoria
            FROM inversionistas
            GROUP BY categoria
            ORDER BY COUNT(*) DESC
            LIMIT 1)
        ELSE categoria
    END AS categoria_imput
FROM inversionistas;