
-- Tabla 1

SELECT 

-- Nombre completo concatenado con 3 valores
t.nombre ||' '|| t.appaterno ||' '|| t.apmaterno AS "Nombre Completo Trabajador",

-- Rut concatenado con DV 
TO_CHAR(t.numrut, '99G999G999') ||'-'|| t.dvrut AS "RUT Trabajador",

-- Valor de descripción desde otra tabla con JOIN
tp.desc_categoria AS "Tipo Trabajador",

-- Nombre de ciudad con mayúsculas
UPPER(c.nombre_ciudad) AS "Ciudad Trabajador",

-- Sueldo base con formato de dinero
TO_CHAR(t.sueldo_base, '$9G999G999') AS "Sueldo Base"

FROM trabajador t
-- Join para tablas con abreviacion
JOIN tipo_trabajador tp ON t.id_categoria_t = tp.id_categoria
JOIN comuna_ciudad c ON t.id_ciudad = c.id_ciudad

-- Filtro para sueldos bases 
WHERE t.sueldo_base BETWEEN 650000 AND 3000000

ORDER BY c.nombre_ciudad DESC, t.sueldo_base;

--------------------------------------------------------------------------------


-- Tabla 2

SELECT 

-- Rut concatenado con DV
TO_CHAR(t.numrut, '99G999G999') ||'-'|| t.dvrut AS "RUT Trabajador",

-- Nombre completo concatenado con 2 valores, con mayúscula al inicio
INITCAP(t.nombre) ||' '|| t.appaterno AS "Nombre Trabajador",

-- Usando COUNT para el total de tickets
COUNT(tc.nro_ticket) AS "Total Tickets",

-- Usando SUM para suma total de montos 
TO_CHAR(SUM(tc.monto_ticket), '$9G999G999') AS "Total Vendido",

TO_CHAR(SUM(ct.valor_comision), '$99G999') AS "Comisión Total",

tp.desc_categoria AS "Tipo Trabajador",

-- Nombre de ciudad con mayúsculas
UPPER(c.nombre_ciudad) AS "Ciudad Trabajador"

FROM trabajador t
-- Join para tablas con abreviacion
JOIN tickets_concierto tc ON t.numrut = tc.numrut_t
JOIN comisiones_ticket ct ON tc.nro_ticket = ct.nro_ticket
JOIN tipo_trabajador tp ON t.id_categoria_t = tp.id_categoria
JOIN comuna_ciudad c ON t.id_ciudad = c.id_ciudad

WHERE tp.desc_categoria LIKE 'CAJERO'

-- Agrupando datos para cálculo de tickets
GROUP BY t.numrut, t.dvrut, t.nombre, t.appaterno, tp.desc_categoria, c.nombre_ciudad
-- Filtro para suma de montos de ticket
HAVING SUM(tc.monto_ticket) > 50000

ORDER BY "Total Vendido" DESC;

--------------------------------------------------------------------------------


-- Tabla 3

SELECT 

-- Rut formateado sin DV
TO_CHAR(t.numrut, '99G999G999') AS "RUT Trabajador",

-- Nombre concatenado con INITCAP para mayúscula al inicio
INITCAP(t.nombre ||' '|| t.appaterno) AS "Nombre Trabajador",

-- Extrayendo año desde fecha
EXTRACT(YEAR FROM t.fecing) AS "Año Ingreso",

-- Restando año actual con año extraido, para años de antigüedad
EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing) AS "Años Antigüedad",

-- Contando datos desde un JOIN
COUNT(af.numrut_carga) AS "Num. Cargas Familiares",

-- Nombre de Isapre con mayúscula inicial
INITCAP(i.nombre_isapre) AS "Nombre Isapre",

-- Sueldo base con formato de dinero
TO_CHAR(t.sueldo_base, '$9G999G999') AS "Sueldo Base",

-- Cálculo de bono para fonasa, con 1% del sueldo 
CASE 
WHEN i.nombre_isapre LIKE 'FONASA' 
THEN TO_CHAR(t.sueldo_base * 0.01, '$99G999')
ELSE '0'
END
AS "Bono Fonasa", 

-- Bono por años de antigüedad, en torno a los años de trabajo 
TO_CHAR(
CASE 
WHEN EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing) <= 10 
THEN t.sueldo_base * 0.1
ELSE t.sueldo_base * 0.15 
END
,'$999G999')
AS "Bono Antigüedad",

INITCAP(a.nombre_afp) AS "Nombre AFP",

UPPER(ec.desc_estcivil) AS "Estado Civil"

FROM trabajador t
LEFT JOIN asignacion_familiar af ON t.numrut = af.numrut_t
JOIN isapre i ON t.cod_isapre = i.cod_isapre
JOIN afp a ON t.cod_afp = a.cod_afp
JOIN est_civil est ON t.numrut = est.numrut_t
JOIN estado_civil ec ON est.id_estcivil_est = ec.id_estcivil 

-- Filtro con trabajadores sin fecha de termino de estado civil
-- o que sea posterior al SYSDATE
WHERE est.fecter_estcivil IS NULL OR est.fecter_estcivil > SYSDATE

GROUP BY t.numrut, t.nombre, t.appaterno, t.fecing, i.nombre_isapre, 
t.sueldo_base, a.nombre_afp, ec.desc_estcivil

ORDER BY t.numrut;
