-- DETECCIÓN DE REGISTROS REPETIDOS
-- =================================================

-- Al mostrar la tabla inversionistas vemos que el registro Alicia - 25 - 2500.25
-- aparece dos veces
SELECT * FROM inversionistas;

-- Retornar únicamente el registro con el mínimo "id" cuando haya repeticiones
-- así como los registros que no están repetidos, usando como criterio "nombre",
-- "edad" y "monto"
SELECT *
FROM inversionistas a
WHERE a.id = (
    SELECT MIN(b.id)
    FROM inversionistas b
    WHERE a.nombre = b.nombre AND a.edad = b.edad AND a.monto = b.monto
);

-- Y la consulta original:
SELECT * FROM inversionistas;

-- La consulta anterior elimina las filas donde "edad" o "monto" tiene
-- valores faltantes

-- Y desde luego podemos modificar la consulta anterior para que
-- elimine duplicados sólo en nombre y edad
SELECT *
FROM inversionistas a
WHERE a.id = (
    SELECT MIN(b.id)
    FROM inversionistas b
    WHERE a.nombre = b.nombre AND a.edad = b.edad
);

-- Y la consulta original:
SELECT * FROM inversionistas;

-- Y podemos desde luego combinar la primera consulta con la limpieza
-- de valores faltantes (para eliminar la fila cuya categoría está vacía)

SELECT *
FROM inversionistas a
WHERE a.id = (
    SELECT MIN(b.id)
    FROM inversionistas b
    WHERE a.nombre = b.nombre AND a.edad = b.edad AND a.monto = b.monto
          AND a.categoria IS NOT NULL
);

-- Y la consulta original:
SELECT * FROM inversionistas;