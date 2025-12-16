-- PARTE 1 - ESCALAMIENTO DE DATOS NUMÉRICOS
-- =================================================

-- Conectarse a la base de datos "transformaciones_db"
-- psql -U postgres -d transformaciones_db

-- Exploración inicial de la tabla "escalamiento"
SELECT * FROM escalamiento;

-- Escalamiento por mínimo y máximo
-- 1. Calcular el máximo y mínimo de cada columna (max, min)
-- 2. Tomar cada valor en cada columna y aplicar la operación resultado = (valor - min)/(max-min)

-- Ejemplo 1: Calcular el máximo y mínimo de cada columna (max, min)
-- Usaremos lo que se conoce como una "Common Table Expression" (CTE) que es
-- como el equivalente de una función en otros lenguajes de programación
-- y que permite calcular y retornar los valores que posteriormente necesitamos
-- en el query. En este caso precisamente usaremos un CTE para calcular el
-- máximo y mínimo de cada columna
WITH min_max AS (
    SELECT
        MIN(feat_a) AS min_a, MAX(feat_a) AS max_a,
        MIN(feat_b) AS min_b, MAX(feat_b) AS max_b
    FROM escalamiento
);
-- En la sintaxis anterior:
-- "min_max" es el alias que daremos a esta CTE
-- Un CTE siempre inicia con WITH y entre paréntesis siempre
-- irán las operaciones a realizar

-- Veamos lo que genera esta CTE
WITH min_max AS (
    SELECT
        MIN(feat_a) AS min_a, MAX(feat_a) AS max_a,
        MIN(feat_b) AS min_b, MAX(feat_b) AS max_b
    FROM escalamiento
)
SELECT * FROM min_max;

-- Ahora sí veamos cómo usar esta CTE para realizar el escalamiento min/max de
-- cada columna de datos
-- Definir el CTE
WITH min_max AS (
    SELECT
        MIN(feat_a) AS min_a, MAX(feat_a) AS max_a,
        MIN(feat_b) AS min_b, MAX(feat_b) AS max_b
    FROM escalamiento
)
-- Y realizar la consulta usando este CTE
SELECT id, feat_a, feat_b, 
    (feat_a - min_a) / (max_a - min_a) AS feat_a_escalada,
    (feat_b - min_b) / (max_b - min_b) AS feat_b_escalada
FROM
    escalamiento, min_max;

-- Ejemplo 2: En ocasiones nos interesa escalar los datos no en el rango
-- de 0 a 1 sino de, por ejemplo, -1 a 1.
-- En este caso sólo cambia la fórmula del escalamiento:
-- 2*((valor-min)/(max-min)) - 1

WITH min_max AS (
    SELECT
        MIN(feat_a) AS min_a, MAX(feat_a) AS max_a,
        MIN(feat_b) AS min_b, MAX(feat_b) AS max_b
    FROM escalamiento
)
SELECT id, feat_a, feat_b,
    2 * ((feat_a - min_a) / (max_a - min_a)) - 1 AS feat_a_escalada,
    2 * ((feat_b - min_b) / (max_b - min_b)) - 1 AS feat_b_escalada
FROM
    escalamiento, min_max;

-- Ejemplo 3: estandarización (z-score)
-- 1. Calcular la media (mu) y la desviación estándar (sigma) de cada columna
-- 2. Tomar cada valor en cada columna y aplicar la operación resultado = (valor - mu)/(sigma)

WITH mu_sigma AS (
    SELECT
        AVG(feat_a) AS mu_a, STDDEV(feat_a) AS s_a,
        AVG(feat_b) AS mu_b, STDDEV(feat_b) AS s_b
    FROM escalamiento
)
SELECT id, feat_a, feat_b,
    (feat_a - mu_a)/s_a AS feat_a_estandarizada,
    (feat_b - mu_b)/s_b AS feat_b_estandarizada
FROM
    escalamiento, mu_sigma;

-- PARTE 2 - NORMALIZACIÓN DE TEXTO (STRINGS)
-- =================================================

-- Mostrar la tabla "strings"
SELECT * FROM strings;

-- Ejemplo 1: usemos la funciones TRIM() para remover espacios en blanco al comienzo
-- y al final
SELECT id, string, TRIM(string) AS trimmed
FROM strings;

-- Ejemplo 2: combinemos LOWER() con TRIM() para remover espacios en blanco al comienzo
-- y al final y para pasar todos los caracteres a minúsculas
SELECT id, string, LOWER(TRIM(string)) AS lower_trimmed
FROM strings;

-- Ejemplo 3: usar SPLIT_PART() para, por ejemplo, sub-dividir un string
SELECT id, string, 
    SPLIT_PART(TRIM(string), ' ', 1) AS palabra_1,
    SPLIT_PART(TRIM(string), ' ', 2) AS palabra_2
FROM strings;

-- PARTE 3 - NORMALIZACIÓN DE TEXTO (STRINGS) USANDO
-- EXPRESIONES REGULARES
-- =================================================

-- Sugerencia: revisar en detalle la lección 18 del curso
-- Python Nivel Intermedio (Introducción a las Expresiones Regulares en Python)

-- Ejemplo 1: eliminar todos los dígitos dentro de un string
SELECT string,
    REGEXP_REPLACE(TRIM(string), '\d', '', 'g') AS sin_numeros
FROM strings;
-- 'd': busca los dígitos entre 0-9
-- '': reemplaza los dígitos con un string vacío
-- 'g': para reemplazar todas las ocurrencias (si no se usa se reemplaza
--      sólo la primera ocurrencia)

-- Ejemplo 2: eliminar caracteres no alfanuméricos (ñ, Ñ, tildes, @ y otros
-- símbolos)
SELECT string, 
    REGEXP_REPLACE(TRIM(string), '[^a-zA-Z0-9\s]', '', 'g') AS solo_alfanumericos
FROM strings;
-- '[^a-zA-Z0-9\s]': busca cualquier caracter que no sea letra, dígito o espacio
-- '': elimina esos caracteres
-- 'g': para reemplazar todas las ocurrencias

-- Ejemplo 3: reemplazar múltiples espacios con uno sólo
SELECT string, 
    REGEXP_REPLACE(TRIM(string), '\s+', ' ', 'g') AS un_solo_espacio
FROM strings;

-- Ejemplo 4: reemplazar una palabra específica con otra
SELECT string,
    REGEXP_REPLACE(string, 'PostgresSQL', 'postgres', 'g') AS palabra_reemplazada
FROM strings;


