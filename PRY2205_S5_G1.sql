--CASO 1
SELECT
    TO_CHAR(c.numrun, 'FM999G999G999') || '-' || c.dvrun AS "RUT Cliente",
    INITCAP(c.pnombre || ' ' || c.appaterno) AS "Nombre Cliente",
    UPPER(po.nombre_prof_ofic) AS "Profesión Cliente",
    c.fecha_inscripcion AS "Fecha Inscripción",
    c.direccion AS "Dirección Cliente"
FROM cliente c 
JOIN profesion_oficio po ON c.cod_prof_ofic = po.cod_prof_ofic
JOIN tipo_cliente tc ON tc.cod_tipo_cliente = c.cod_tipo_cliente 
WHERE 
tc.nombre_tipo_cliente = 'Trabajadores dependientes'
AND
po.nombre_prof_ofic IN ('Contador', 'Vendedor') 
AND  
EXTRACT(YEAR FROM c.fecha_inscripcion) > (SELECT ROUND(AVG(EXTRACT(YEAR FROM fecha_inscripcion))) FROM cliente) 
ORDER BY c.numrun ASC;

--CASO 2
CREATE TABLE CLIENTES_CUPOS_COMPRA AS
SELECT
    c.numrun || '-' || c.dvrun AS "RUT_CLIENTE",
    EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM c.fecha_nacimiento) AS "EDAD",
    '&' || TO_CHAR(t.cupo_disp_compra, 'FM999G999G999') AS "CUPO_DISPONIBLE_COMPRA",
    UPPER(tc.nombre_tipo_cliente) AS "TIPO_CLIENTE"
FROM cliente c
JOIN tarjeta_cliente t ON c.numrun = t.numrun
JOIN tipo_cliente tc ON tc.cod_tipo_cliente = c.cod_tipo_cliente
WHERE t.cupo_disp_compra >= (SELECT MAX(ta.cupo_disp_compra) FROM tarjeta_cliente ta 
WHERE EXTRACT(YEAR FROM FECHA_SOLIC_TARJETA) = EXTRACT(YEAR FROM SYSDATE)- 1)
ORDER BY "EDAD" ASC;

COMMIT;

SELECT * FROM CLIENTES_CUPOS_COMPRA
ORDER BY "EDAD" ASC;