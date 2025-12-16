-- PARTE 1: EXPLORACIÓN INICIAL DE LA BASE DE DATOS
-- =================================================

-- Conectarse a la base de datos
psql -U postgres -d nba_db

-- Verificar tipos de datos
\d players

-- Verificar número de registros
SELECT COUNT(*) FROM players;

-- Mirada inicial a la tabla
SELECT * FROM players;

-- Realizar manejo de datos faltantes (si aplica)
SELECT * FROM players
WHERE player_name IS NULL OR
      salary IS NULL OR
      position IS NULL OR
      age IS NULL OR
      games_played IS NULL OR
      field_goals_pctg IS NULL OR
      three_pt_pctg IS NULL OR
      two_pt_pctg IS NULL OR
      free_throws_pctg IS NULL OR 
      points_per_game IS NULL;

-- En total tenemos 34 registros con datos incompletos
-- Eliminaremos estos registros y almacenaremos el resultado en una
-- nueva tabla (players_cleaned) dentro de la base de datos

-- CTE para preservar filas completas
WITH datos_completos AS (
    SELECT * FROM players
    WHERE player_name IS NOT NULL AND
          salary IS NOT NULL AND
          position IS NOT NULL AND
          age IS NOT NULL AND
          games_played IS NOT NULL AND
          field_goals_pctg IS NOT NULL AND
          three_pt_pctg IS NOT NULL AND
          two_pt_pctg IS NOT NULL AND
          free_throws_pctg IS NOT NULL AND 
          points_per_game IS NOT NULL
)
-- Y almacenar el resultado en la nueva tabla "players_cleaned"
SELECT * INTO players_cleaned FROM datos_completos;

-- Verificar que tenemos una nueva tabla
\d

-- Y mostrar cantidad de registros en la tabla original y en la nueva tabla
-- (467 vs. 433)
SELECT COUNT(*) FROM players;
SELECT COUNT(*) FROM players_cleaned;

-- PARTE 2: ANÁLISIS UNIVARIADO DE VARIABLES NUMÉRICAS
-- =================================================

-- Medidas de tendencia central y de dispersión: promedio, mediana, desviación estándar
-- y rango intercuartiles de las variables numéricas

-- Veamos por ejemplo estas medidas para el caso de los salarios
WITH medidas_salarios AS (
    SELECT
        AVG(salary) AS mu, 
        STDDEV(salary) AS s,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary) AS mediana, 
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY salary) - PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY salary) AS iqr
    FROM players_cleaned
)
SELECT * FROM medidas_salarios;

-- Resulta más fácil interpretar lo anterior representando los salarios en millones de dólares

-- Comencemos creando la columna "salary_m"
ALTER TABLE players_cleaned
ADD COLUMN salary_m NUMERIC;

-- Actualizar la columna con los valores calculados
UPDATE players_cleaned
SET salary_m = ROUND(salary / 1000000, 2);

-- Y verifiquemos que la tabla ha sido actualizada correctamente
SELECT salary, salary_M FROM players_cleaned ORDER BY salary_m DESC;

-- Y ahora sí veamos las medidas de interés para los salarios y agreguemos
-- redondeo a la media y a la desviación estándar
WITH medidas_salarios AS (
    SELECT
        ROUND(AVG(salary_M),1) AS mu, 
        ROUND(STDDEV(salary_M),1) AS s, 
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_M) AS mediana,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY salary_M) - PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY salary_M) AS iqr
    FROM players_cleaned
)
SELECT * FROM medidas_salarios;

-- Y anotemos algunas observaciones:
-- - Hay grandes diferencias entre media vs. mediana y desviación vs. IQR lo cual
--   indica la presencia de "outliers": salarios o muy bajos o muy altos con 
--   respecto al rango normal

-- Veamos un poco más en detalle la distribución de los salarios. Creemos un CTE
-- que calcule el mínimo, el Q1, Q2, Q3 y el máximo de los salarios
WITH rangos_salarios AS (
    SELECT 
        MIN(salary_m) as min,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY salary_m) AS q1,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_m) AS q2,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY salary_m) AS q3,
        MAX(salary_m) as max
    FROM players_cleaned
)
SELECT * FROM rangos_salarios;

-- Observaciones:
-- - El 75% de los jugadores tienen salarios que oscilan entre 0.01 y 11.22 millones de dólares
-- - El 25% restante tiene salarios que van desde los 11.22 hasta los 48.07 millones de dólares
-- - Efectivamente hay un sesgo en la distribución de los salarios

-- Realicemos un análisis ahora sobre las edades
WITH rangos_edades AS (
    SELECT 
        MIN(age) as min,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY age) AS q1,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY age) AS q2,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY age) AS q3,
        MAX(age) as max
    FROM players_cleaned
)
SELECT * FROM rangos_edades;

-- Observaciones:
-- - El 75% de los jugadores tienen edades que oscilan entre los 19 y los 29 años y
--   el 25% restante tiene edades entre 29 y 42 años

-- PARTE 3: ANÁLISIS UNIVARIADO DE VARIABLES CATEGÓRICAS
-- =================================================

-- Analicemos la variable categórica "position". Veamos inicialmente las diferentes
-- posiciones

SELECT DISTINCT(position) FROM players_cleaned;

-- Observaciones:
-- Tenemos 9 diferentes posiciones para los jugadores: 
--   - PG: point guard
--   - PF: power forward
--   - SF-SG: small forward - shooting guard
--   - PG-SG: point guard - shooting guard
--   - C: center
--   - SG: shooting guard
--   - SG-PG: shooting guard - point guard
--   - SF: small forward
--   - SF-PF: small forward - power forward

-- Y veamos por ejemplo cuántos jugadores hay en cada una de las posiciones en la base de datos
SELECT position, COUNT(*) as nro_jugadores
FROM players_cleaned
GROUP BY position
ORDER BY nro_jugadores DESC;


