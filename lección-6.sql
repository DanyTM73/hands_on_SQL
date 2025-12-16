-- PARTE 1: COMPARANDO VARIABLES NUMÉRICAS VS. NUMÉRICAS
-- =================================================

-- Podemos usar herramientas como el cálculo del índice de correlación (lección 11 del
--  curso Estadística Descriptiva)

-- ¿Existe alguna relación entre el salario y el número de puntos por juego?
-- Podemos calcular el índice de correlación entre la columna "salary_m" y la columna
--  "points_per_game"

SELECT CORR(salary_m, points_per_game) AS corr_salary_ppgame
FROM players_cleaned;

-- Observación:
-- - Existe una correlación positiva (cercana a 0.8) entre el salario y los puntos
--   obtenidos en cada juego. Definitivamente este parece ser un factor asociado
--   a salarios más altos

-- Y podemos "hilar más fino" y ver el índice de correlación entre el salario y
--   variables como "field_goals_pctg", "three_pt_pctg", "two_pt_pctg", "free_throws_pctg"
SELECT
    ROUND(CORR(salary_m, points_per_game)::numeric,2) AS corr_salary_ppgame,
    ROUND(CORR(salary_m, field_goals_pctg)::numeric,2) AS corr_salary_fieldgp,
    ROUND(CORR(salary_m, three_pt_pctg)::numeric,2) AS corr_salary_threegp,
    ROUND(CORR(salary_m, two_pt_pctg)::numeric,2) AS corr_salary_twogp,
    ROUND(CORR(salary_m, free_throws_pctg)::numeric,2) AS corr_salary_freetp
FROM players_cleaned;

-- Observación:
-- - Realmente no existe correlación entre el salario y el porcentaje de puntos obtenidos
--   para diferentes categorías (1 punto, 2 puntos, 3 puntos o porcentaje de puntos totales)
--   lo más relevante sigue siendo el número de puntos por juego

-- Veamos qué relación existe entre el salario obtenido y la edad de los jugadores
SELECT CORR(salary_m, age) AS corr_salary_age
FROM players_cleaned;

-- Observación:
-- - El índice de correlación obtenido es de tan sólo 0.4 así que no existe relación ni
--   directa ni inversa entre el salario de los jugadores y su edad

-- Y por último veamos qué relación existe entre el salario obtenido y el número de juegos
-- jugados
SELECT CORR(salary_m, games_played) AS corr_salary_gp
FROM players_cleaned;

-- Observación:
-- - El índice de correlación es de tan sólo 0.3 así que no existe relación
--   entre el salario y la cantidad de juegos

-- PARTE 2: COMPARANDO VARIABLES CATEGÓRICAS VS. NUMÉRICAS
-- =================================================

-- En este caso, además del nombre, únicamente tenemos una variable categórica ("position").
-- Intentemos responder a la pregunta: ¿cuáles son las posiciones asociadas a mayores salarios?

-- Podemos calcular, por cada posición, el promedio de los salarios

SELECT position, ROUND(AVG(salary_m),1) AS promedio_salario
FROM players_cleaned
GROUP BY position
ORDER BY promedio_salario DESC;

-- Observaciones:
-- - Es evidente que la posición PG-SG (point guard - shooting guard) es la que con gran
--   diferencia tiene un salario promedio más alto (21.5 millones de dólares), seguida
--   por la posición SG-PG (shooting guard - point guard) con 16.7 millones de promedio
--   y por las posiciones PG (point guard) y SF-SG  (small forward - shooting guard) 
--   ambas con alrededor de 12 millones de salario.
-- - La posición con más baja remuneración es SF-PF (small forward - power forward) con un
--   promedio de 3 millones de dólares
-- - Definitivamente los mejores salarios son para los jugadores con un perfil más
--   de distribuidores de juego y de marcación de puntos para el equipo

-- PARTE 3: ANÁLISIS MULTIVARIADO
-- =================================================

-- Podemos combinar variables categóricas con numéricas con diferentes herramientas aprendidas
-- hasta el momento para realizar un anális más a profundidad.

-- Por ejemplo, analicemos por cada posición (variable categórica) no sólo el promedio salarial
-- sino además el promedio de puntos por juego (el cual vimos, en la primera parte, que era
-- la variable más relevante para definir el salario)

SELECT position, 
       ROUND(AVG(salary_m),1) AS promedio_salario,
       ROUND(AVG(points_per_game),1) AS promedio_ppg
FROM players_cleaned
GROUP BY position
ORDER BY promedio_salario DESC;

-- Observaciones:
-- - Este análisis nos permite comprobar nuevamente que la posición PG-SG es la que
--   tiene un mayor salario y que esto está asociado directamente con el promedio
--   de puntos por partido (que es de 16.1 para estos jugadores)
-- - Y de nuevo la posición con un nivel salarial más bajo es SF-PF que a su vez
--   en promedio tiene el número de puntos por partido más bajo (3.0)

-- Y podemos también añadir a las variables anteriores un análisis a nivel de edad promedio 
SELECT position, 
       ROUND(AVG(salary_m),1) AS promedio_salario,
       ROUND(AVG(points_per_game),1) AS promedio_ppg,
       ROUND(AVG(age),1) AS promedio_edad
FROM players_cleaned
GROUP BY position
ORDER BY promedio_salario DESC;

-- Observaciones:
-- - Y acá también hay un dato interesante, pues no sólo los jugadores mejor pagos
--   son los más "veteranos" (con un promedio de edad de 33 años) sino que además
--   los de menor salario tienen la edad promedio más baja (23 años)

