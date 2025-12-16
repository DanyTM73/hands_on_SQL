-- PASO 0: VERIFICAR SI HAY DATOS FALTANTES O VALORES EXTREMOS
-- Y REALIZAR EL MANEJO DE LOS MISMOS
-- =================================================

-- En este caso este dataset es "ideal"

-- PARTE 1a: EXPLORAR LOS TIPOS DE DATOS QUE TENEMOS EN CADA VARIABLE
-- (COLUMNA)
-- =================================================

\d diabetes
-- Tenemos variables categóricas y numéricas. Aunque algunas variables
-- numéricas son realmente categóricas

-- Explorar variables categóricas (incluso las que parecen ser numéricas)
SELECT DISTINCT(gender) FROM diabetes_preproc; -- Other, Male, Female 
SELECT DISTINCT(hypertension) FROM diabetes_preproc; -- 0, 1
SELECT DISTINCT(heart_disease) FROM diabetes_preproc; -- 0, 1
SELECT DISTINCT(diabetes) FROM diabetes_preproc; -- True/False

-- PARTE 1b: ELIMINAR COLUMNAS IRRELEVANTES Y CREAR NUEVA TABLA
-- =================================================

-- Eliminar columnas que resultan irrelevantes:
-- year y location
CREATE TABLE diabetes_preproc AS
SELECT gender, age, hypertension, heart_disease, bmi, hbA1c_level, blood_glucose_level, diabetes
FROM diabetes;

\d diabetes_preproc

-- PARTE 2: CONVERSIÓN DE TIPOS DE DATOS Y TRANSFORMACIÓN DE VARIABLES
-- =================================================

-- Convertir la variable a predecir (diabetes) de True/False (character) a 1/0 (numeric)

-- Actualizar tabla
UPDATE diabetes_preproc
SET diabetes = CASE
    WHEN diabetes = 'True' THEN '1.0'
    WHEN diabetes = 'False' THEN '0.0'
END;

SELECT diabetes FROM diabetes_preproc;

-- Y cambiar tipo de dato: '1.0'/'0.0' de character a float
ALTER TABLE diabetes_preproc
ALTER COLUMN diabetes SET DATA TYPE FLOAT
USING diabetes::FLOAT;

-- Transformar la columna "gender" al formato one-hot y eliminar gender original

-- Añadir nuevas columnas
ALTER TABLE diabetes_preproc ADD COLUMN gender_other FLOAT DEFAULT 0;
ALTER TABLE diabetes_preproc ADD COLUMN gender_female FLOAT DEFAULT 0;
ALTER TABLE diabetes_preproc ADD COLUMN gender_male FLOAT DEFAULT 0;

-- Y poblar columnas
UPDATE diabetes_preproc
SET gender_other = CASE WHEN gender = 'Other' THEN 1 ELSE 0 END,
    gender_female = CASE WHEN gender = 'Female' THEN 1 ELSE 0 END,
    gender_male = CASE WHEN gender = 'Male' THEN 1 ELSE 0 END;

-- Y eliminar columna "gender" original
ALTER TABLE diabetes_preproc
DROP COLUMN gender;

SELECT gender_other, gender_female, gender_male FROM diabetes_preproc;

-- Convertir columnas de tipo numérico a FLOAT:
ALTER TABLE diabetes_preproc
ALTER COLUMN age SET DATA TYPE FLOAT USING age::FLOAT,
ALTER COLUMN hypertension SET DATA TYPE FLOAT USING hypertension::FLOAT,
ALTER COLUMN heart_disease SET DATA TYPE FLOAT USING heart_disease::FLOAT,
ALTER COLUMN bmi SET DATA TYPE FLOAT USING bmi::FLOAT, 
ALTER COLUMN hba1c_level SET DATA TYPE FLOAT USING hba1c_level::FLOAT, 
ALTER COLUMN blood_glucose_level SET DATA TYPE FLOAT USING blood_glucose_level::FLOAT;

-- PARTE 3: REALIZAR EL ESCALAMIENTO DE LAS VARIABLES NUMÉRICAS
-- AL RANGO DE 0 A 1
-- =================================================

-- Calcular y almacenar factores de escalamiento
WITH escalamiento AS (
    SELECT
        MIN(bmi) AS min_bmi, MAX(bmi) as max_bmi,
        MIN(hbA1c_level) AS min_hg, MAX(hbA1c_level) AS max_hg,
        MIN(blood_glucose_level) as min_gluc, MAX(blood_glucose_level) as max_gluc
    FROM diabetes_preproc
)
SELECT * FROM escalamiento;

CREATE TABLE factores_escalamiento AS
WITH escalamiento AS (
    SELECT
        MIN(age) AS min_age, MAX(age) AS max_age,
        MIN(bmi) AS min_bmi, MAX(bmi) AS max_bmi,
        MIN(hbA1c_level) AS min_hg, MAX(hbA1c_level) AS max_hg,
        MIN(blood_glucose_level) AS min_gluc, MAX(blood_glucose_level) AS max_gluc
    FROM diabetes_preproc
)
SELECT * FROM escalamiento;

-- Escalar variables numéricas
WITH escalamiento AS (
    SELECT
        MIN(age) AS min_age, MAX(age) AS max_age,
        MIN(bmi) AS min_bmi, MAX(bmi) AS max_bmi,
        MIN(hbA1c_level) AS min_hg, MAX(hbA1c_level) AS max_hg,
        MIN(blood_glucose_level) AS min_gluc, MAX(blood_glucose_level) AS max_gluc
    FROM diabetes_preproc
)
UPDATE diabetes_preproc
SET
    age = (age- min_age)/(max_age - min_age),
    bmi = (bmi - min_bmi)/(max_bmi-min_bmi),
    hbA1c_level = (hbA1c_level - min_hg)/(max_hg-min_hg), 
    blood_glucose_level = (blood_glucose_level-min_gluc)/(max_gluc-min_gluc)
FROM escalamiento;

SELECT age, bmi, hbA1c_level, blood_glucose_level FROM diabetes_preproc;