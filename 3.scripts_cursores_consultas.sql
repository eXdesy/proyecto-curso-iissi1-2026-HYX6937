-- R.G.01 | Mejorar la precisión de la información del transporte
-- RF.01 | Última parada registrada
WITH ultimos AS (
    SELECT r.*,ROW_NUMBER() OVER (PARTITION BY r.id_bus ORDER BY r.id DESC) AS reciente
    FROM parada_bus r
)
SELECT b.matricula,p.nombre,pl.orden FROM ultimos u JOIN bus b ON b.id=u.id_bus
JOIN parada p ON p.id=u.id_parada
JOIN parada_linea pl ON pl.id_linea=u.id_linea AND pl.id_parada=u.id_parada
WHERE u.reciente=1;

-- R.G.02 | Consultar la ocupación de los autobuses
-- RF.02 | Aforo
SELECT matricula,capacidad_maxima-capacidad_restante AS pasajeros,
       capacidad_restante AS plazas_libres FROM bus;

-- R.G.02 | Consultar la ocupación de los autobuses
-- RF.03 | Capacidad y estado
SELECT matricula,capacidad_maxima,capacidad_restante=0 AS completo FROM bus;

-- R.G.04 | Facilitar la gestión del transporte
-- RF.04 | Contar la subida y la bajada en sus fechas respectivas
WITH movimientos AS (
    SELECT id_bus,DATE(fecha_y_hora_inicio) AS dia,parada_inicio AS parada_id,1 AS sube,0 AS baja FROM viaje

    UNION ALL
    SELECT id_bus,DATE(fecha_y_hora_fin) AS dia,parada_fin,0,1 FROM viaje
    WHERE fecha_y_hora_fin IS NOT NULL
)
SELECT m.id_bus,m.dia,p.codigo,p.nombre,SUM(m.sube) AS subidas,SUM(m.baja) AS bajadas
FROM movimientos m JOIN parada p ON p.id=m.parada_id GROUP BY m.id_bus,m.dia,p.id,p.codigo,p.nombre;

-- R.G.09 | Gestionar las líneas y las paradas
-- RF.05 | Itinerario ordenado
SELECT l.numero AS linea,pl.orden AS orden,p.codigo,p.nombre,p.calle
FROM parada_linea pl JOIN parada p ON p.id=pl.id_parada
JOIN linea_bus l ON l.id=pl.id_linea ORDER BY l.numero,pl.orden;

-- R.G.09 | Gestionar las líneas y las paradas
-- RF.06 | Parada y líneas, incluso sin servicio
SELECT p.codigo,p.nombre,p.calle,l.numero AS linea
FROM parada p LEFT JOIN parada_linea pl ON pl.id_parada=p.id
LEFT JOIN linea_bus l ON l.id=pl.id_linea ORDER BY p.codigo, l.numero;

-- R.G.07 | Registrar el historial completo de viajes y transacciones
-- RF.07 | Pagos por método y periodo
SELECT p.id,v.fecha_y_hora_inicio,p.metodo,p.cantidad,p.trasbordo
FROM pago p JOIN viaje v ON v.id=p.id_viaje
ORDER BY p.metodo,v.fecha_y_hora_inicio DESC;

-- R.G.03 | Digitalizar los títulos de transporte
-- RF.08 | Bonobús e historial, incluidos bonos sin viajes
SELECT b.id_cliente,b.id,b.saldo,b.ilimitado,b.vinculado_nfc,h.id_viaje,h.fecha_y_hora_inicio,h.cantidad
FROM bonobus b LEFT JOIN (
    SELECT v.id_bonobus,p.id_viaje,v.fecha_y_hora_inicio,p.cantidad
    FROM viaje v JOIN pago p ON p.id_viaje=v.id WHERE p.metodo='BONOBUS'
) h ON h.id_bonobus=b.id
ORDER BY b.id_cliente,b.id, h.fecha_y_hora_inicio DESC;

-- R.G.07 | Registrar el historial completo de viajes y transacciones
-- RF.09 | Trasbordos del cliente
SELECT bo.id_cliente,v.id,v.fecha_y_hora_inicio,l.numero AS linea,p.cantidad
FROM viaje v JOIN bonobus bo ON bo.id=v.id_bonobus JOIN pago p ON p.id_viaje=v.id
JOIN bus b ON b.id=v.id_bus LEFT JOIN linea_bus l ON l.id=b.id_linea
WHERE p.trasbordo=1 AND p.metodo='BONOBUS'
ORDER BY v.fecha_y_hora_inicio DESC;

-- R.G.06 | Administrar el histórico de incidencias y soporte
-- RF.10 | Incidencias abiertas por línea
SELECT b.id_linea,b.matricula,i.fecha_y_hora,i.motivo,i.estado,u.nombre,u.apellidos
FROM incidencia i JOIN bus b ON b.id=i.id_bus JOIN usuario u ON u.id=i.id_conductor
WHERE i.estado<>'solucionada' ORDER BY i.fecha_y_hora DESC;

-- R.G.01 | Mejorar la precisión de la información del transporte
-- RF.11 | Paradas pendientes, aunque la numeración tenga saltos
WITH sb_pasos AS (
    SELECT r.*,pl.orden,
           ROW_NUMBER() OVER (PARTITION BY r.id_bus ORDER BY r.id DESC) AS reciente
    FROM parada_bus r
    LEFT JOIN parada_linea pl ON pl.id_linea=r.id_linea AND pl.id_parada=r.id_parada
)
SELECT s.id_bus,d.id_parada AS destino,COUNT(*) AS restantes FROM sb_pasos s
JOIN parada_linea d ON d.id_linea=s.id_linea
JOIN parada_linea x ON x.id_linea=s.id_linea AND x.orden>s.orden AND x.orden<=d.orden
WHERE s.reciente=1 GROUP BY s.id_bus,d.id_parada;

-- R.G.03 | Digitalizar los títulos de transporte
-- RF.12 | Margen y recarga mínima
SELECT id_cliente,id AS bono,saldo,IF(ilimitado,0,50-saldo) AS maximo_recargable,
       (NOT ilimitado AND saldo<=45) AS admite_recarga
FROM bonobus;

-- R.G.07 | Registrar el historial completo de viajes y transacciones
-- RF.13 | Paradas en las que sube o baja el cliente
SELECT s.id_cliente,p.codigo,p.nombre,l.numero AS linea FROM sube_o_baja s JOIN parada p ON p.id=s.id_parada
LEFT JOIN parada_linea pl ON pl.id_parada=p.id LEFT JOIN linea_bus l ON l.id=pl.id_linea
ORDER BY s.id_cliente,p.codigo,l.numero;

-- R.G.09 | Gestionar las líneas y las paradas
-- RF.14 | Líneas en el sentido solicitado
SELECT a.id_parada AS origen,d.id_parada AS destino,l.numero AS linea,a.orden AS orden_origen,d.orden AS orden_destino
FROM parada_linea a JOIN parada_linea d ON d.id_linea=a.id_linea
JOIN linea_bus l ON l.id=a.id_linea
WHERE a.orden<d.orden;

-- R.G.01 | Mejorar la precisión de la información del transporte
-- RF.15 | Duración de cada tramo por hora de salida
WITH sb_pasos AS (
    SELECT r.*,pl.orden,
           ROW_NUMBER() OVER (PARTITION BY r.id_bus ORDER BY r.id DESC) AS reciente,
           LEAD(r.id_parada) OVER secuencia AS siguiente,
           LEAD(r.hora_llegada) OVER secuencia AS llegada_siguiente
    FROM parada_bus r
    LEFT JOIN parada_linea pl ON pl.id_linea=r.id_linea AND pl.id_parada=r.id_parada
    WINDOW secuencia AS (PARTITION BY r.id_bus ORDER BY r.id)
), ruta AS (
    SELECT id_linea,orden,LEAD(id_parada) OVER (PARTITION BY id_linea ORDER BY orden) AS posterior
    FROM parada_linea
), sb_tramos AS (
    SELECT s.*,TIMESTAMPDIFF(SECOND,hora_salida,llegada_siguiente)/60.0 AS minutos
    FROM sb_pasos s JOIN ruta r ON r.id_linea=s.id_linea AND r.orden=s.orden
    WHERE r.posterior=s.siguiente AND llegada_siguiente>=hora_salida
)
SELECT id_linea,id_parada AS origen,siguiente AS destino,id_bus,hora_salida,llegada_siguiente,ROUND(minutos,2) AS minutos
FROM sb_tramos ORDER BY id_linea,id_bus,hora_salida;

-- R.G.02 | Consultar la ocupación de los autobuses
-- RF.16 | Destinos de los pasajeros a bordo
SELECT v.id_bus,p.codigo,p.nombre,COUNT(*) AS pasajeros FROM viaje v JOIN parada p ON p.id=v.parada_fin
WHERE v.fecha_y_hora_fin IS NULL GROUP BY v.id_bus,p.id,p.codigo,p.nombre;

-- R.G.06 | Administrar el histórico de incidencias y soporte
-- RF.17 | Avisos del conductor
SELECT id_conductor,id,id_bus,fecha_y_hora,motivo,estado FROM incidencia
ORDER BY id_conductor, fecha_y_hora DESC;

-- R.G.06 | Administrar el histórico de incidencias y soporte
-- RF.18 | Historial del vehículo
SELECT i.id_bus,i.fecha_y_hora,i.motivo,i.estado,u.nombre,u.apellidos
FROM incidencia i JOIN usuario u ON u.id=i.id_conductor
ORDER BY i.id_bus, i.fecha_y_hora DESC;

-- R.G.01 | Mejorar la precisión de la información del transporte
-- RF.19 | Llegadas. Sin histórico completo se muestra NULL en lugar de sumar solo parte del trayecto.
WITH sb_pasos AS (
    SELECT r.*,pl.orden,
           ROW_NUMBER() OVER (PARTITION BY r.id_bus ORDER BY r.id DESC) AS reciente,
           LEAD(r.id_parada) OVER secuencia AS siguiente,
           LEAD(r.hora_llegada) OVER secuencia AS llegada_siguiente
    FROM parada_bus r
    LEFT JOIN parada_linea pl ON pl.id_linea=r.id_linea AND pl.id_parada=r.id_parada
    WINDOW secuencia AS (PARTITION BY r.id_bus ORDER BY r.id)
), ruta AS (
    SELECT id_linea,orden,LEAD(id_parada) OVER (PARTITION BY id_linea ORDER BY orden) AS posterior
    FROM parada_linea
), sb_tramos AS (
    SELECT s.*,TIMESTAMPDIFF(SECOND,hora_salida,llegada_siguiente)/60.0 AS minutos
    FROM sb_pasos s JOIN ruta r ON r.id_linea=s.id_linea AND r.orden=s.orden
    WHERE r.posterior=s.siguiente AND llegada_siguiente>=hora_salida
), medias AS (
    SELECT id_linea,orden,AVG(minutos) AS media FROM sb_tramos GROUP BY id_linea,orden
)
SELECT d.id_parada AS destino,b.matricula,l.numero AS linea,COUNT(*) AS tramos,
       IF(COUNT(m.media)=COUNT(*),ROUND(SUM(m.media),2),NULL) AS minutos_estimados
FROM sb_pasos s JOIN bus b ON b.id=s.id_bus JOIN linea_bus l ON l.id=s.id_linea
JOIN parada_linea d ON d.id_linea=l.id
JOIN parada_linea x ON x.id_linea=l.id AND x.orden>=s.orden AND x.orden<d.orden
LEFT JOIN medias m ON m.id_linea=l.id AND m.orden=x.orden
WHERE s.reciente=1 AND b.capacidad_restante>0
GROUP BY d.id_parada,b.id,b.matricula,l.numero ORDER BY destino,COUNT(m.media)<>COUNT(*),minutos_estimados;

-- R.G.02 | Consultar la ocupación de los autobuses
-- RF.20 | Ocupación superior al 80 %
WITH sb_pasos AS (
    SELECT r.*,pl.orden,
           ROW_NUMBER() OVER (PARTITION BY r.id_bus ORDER BY r.id DESC) AS reciente
    FROM parada_bus r
    LEFT JOIN parada_linea pl ON pl.id_linea=r.id_linea AND pl.id_parada=r.id_parada
)
SELECT b.id_linea,b.matricula,ROUND(100*(1-b.capacidad_restante/NULLIF(b.capacidad_maxima,0)),2) AS porcentaje,
       IF(b.capacidad_restante=0,'completo','alta') AS nivel,p.nombre AS ultima_parada
FROM bus b LEFT JOIN sb_pasos s ON s.id_bus=b.id AND s.reciente=1
LEFT JOIN parada p ON p.id=s.id_parada
WHERE b.capacidad_restante*5<b.capacidad_maxima
ORDER BY b.capacidad_restante=0 DESC,porcentaje DESC;

-- R.G.01 | Mejorar la precisión de la información del transporte
-- RF.21 | Media por tramo, día de la semana y franja horaria
WITH sb_pasos AS (
    SELECT r.*,pl.orden,
           LEAD(r.id_parada) OVER secuencia AS siguiente,
           LEAD(r.hora_llegada) OVER secuencia AS llegada_siguiente
    FROM parada_bus r
    LEFT JOIN parada_linea pl ON pl.id_linea=r.id_linea AND pl.id_parada=r.id_parada
    WINDOW secuencia AS (PARTITION BY r.id_bus ORDER BY r.id)
), ruta AS (
    SELECT id_linea,orden,LEAD(id_parada) OVER (PARTITION BY id_linea ORDER BY orden) AS posterior
    FROM parada_linea
), sb_tramos AS (
    SELECT s.*,TIMESTAMPDIFF(SECOND,hora_salida,llegada_siguiente)/60.0 AS minutos
    FROM sb_pasos s JOIN ruta r ON r.id_linea=s.id_linea AND r.orden=s.orden
    WHERE r.posterior=s.siguiente AND llegada_siguiente>=hora_salida
)
SELECT id_linea,id_parada AS origen,siguiente AS destino,WEEKDAY(hora_salida)+1 AS dia_semana,
       HOUR(hora_salida) AS franja,COUNT(*) AS pasos,ROUND(AVG(minutos),2) AS minutos_medios
FROM sb_tramos GROUP BY id_linea,id_parada,siguiente,WEEKDAY(hora_salida),HOUR(hora_salida)
ORDER BY id_linea,id_parada,dia_semana,franja;

-- R.G.07 | Registrar el historial completo de viajes y transacciones
-- RF.22 | Pares candidatos a trasbordo, sin dar por hecho que corresponda el descuento
SELECT a.id_bonobus,a.id AS viaje_1,z.id AS viaje_2,b.id_linea AS linea_1,c.id_linea AS linea_2,
       TIMESTAMPDIFF(MINUTE,a.fecha_y_hora_inicio,z.fecha_y_hora_inicio) AS minutos,
       q.trasbordo AS aplicado,q.cantidad
FROM viaje a JOIN viaje z ON z.id_bonobus=a.id_bonobus
    AND z.fecha_y_hora_inicio>a.fecha_y_hora_inicio
    AND z.fecha_y_hora_inicio<a.fecha_y_hora_inicio+INTERVAL 1 HOUR
JOIN bus b ON b.id=a.id_bus JOIN bus c ON c.id=z.id_bus
JOIN pago p ON p.id_viaje=a.id JOIN pago q ON q.id_viaje=z.id
WHERE b.id_linea<>c.id_linea AND p.metodo='BONOBUS' AND q.metodo='BONOBUS';

-- R.G.04 | Facilitar la gestión del transporte
-- RF.23 | Recaudación por línea y método
SELECT DATE(v.fecha_y_hora_inicio) AS dia,l.numero AS linea,p.metodo,COUNT(*) AS viajes,SUM(p.cantidad) AS recaudacion
FROM pago p JOIN viaje v ON v.id=p.id_viaje JOIN bus b ON b.id=v.id_bus
LEFT JOIN linea_bus l ON l.id=b.id_linea
GROUP BY dia,l.numero,p.metodo ORDER BY dia, l.numero,p.metodo;

-- R.G.08 | Supervisar el estado legal y técnico de la flota
-- RF.24 | ITV vencida o próxima
SELECT b.matricula,l.numero AS linea,b.fecha_proxima_itv,
       IF(b.fecha_proxima_itv<CURDATE(),'vencida','próxima') AS estado_itv,COUNT(i.id) AS abiertas
FROM bus b LEFT JOIN linea_bus l ON l.id=b.id_linea
LEFT JOIN incidencia i ON i.id_bus=b.id AND i.estado<>'solucionada'
WHERE b.fecha_proxima_itv<=CURDATE()+INTERVAL 30 DAY
GROUP BY b.id,b.matricula,l.numero,b.fecha_proxima_itv ORDER BY b.fecha_proxima_itv;

-- R.G.04 | Facilitar la gestión del transporte
-- RF.25 | Agregar por separado para no multiplicar incidencias por peticiones
WITH carga AS (
    SELECT a.id_usuario,u.nombre,u.apellidos,
      (SELECT COUNT(*) FROM atencion_cliente t WHERE t.id_admin=a.id_usuario
       AND t.estado IN ('en espera','procesando')) AS peticiones,
      (SELECT COUNT(*) FROM incidencia i WHERE i.id_admin=a.id_usuario
       AND i.estado IN ('enviada','en proceso')) AS incidencias
    FROM admin a JOIN usuario u ON u.id=a.id_usuario
)
SELECT carga.*,peticiones+incidencias AS total FROM carga ORDER BY total DESC;

-- R.G.03 | Digitalizar los títulos de transporte
-- RF.26 | Últimos 28 días, incluidas las semanas sin gasto
SELECT bo.id,bo.id_cliente,bo.saldo,SUM(p.cantidad)/4 AS media_semanal
FROM bonobus bo JOIN viaje v ON v.id_bonobus=bo.id JOIN pago p ON p.id_viaje=v.id
WHERE bo.ilimitado=0 AND p.metodo='BONOBUS'
AND v.fecha_y_hora_inicio>=NOW()-INTERVAL 28 DAY AND v.fecha_y_hora_inicio<NOW()
GROUP BY bo.id,bo.id_cliente,bo.saldo HAVING bo.saldo<SUM(p.cantidad)/4;

-- R.G.07 | Registrar el historial completo de viajes y transacciones
-- RF.27 | Clientes que han viajado con bono en todas las líneas con autobús
SELECT u.id,u.nombre,u.apellidos,COUNT(DISTINCT b.id_linea) AS lineas
FROM usuario u JOIN bonobus bo ON bo.id_cliente=u.id JOIN viaje v ON v.id_bonobus=bo.id
JOIN pago p ON p.id_viaje=v.id JOIN bus b ON b.id=v.id_bus
WHERE p.metodo='BONOBUS' AND b.id_linea IS NOT NULL
GROUP BY u.id,u.nombre,u.apellidos
HAVING COUNT(DISTINCT b.id_linea)=(SELECT COUNT(DISTINCT id_linea) FROM bus);

-- R.G.01 | Mejorar la precisión de la información del transporte
-- RF.28 | Paradas sin ningún paso en las últimas 2 horas, incluidas las que no pertenecen a ninguna línea
SELECT p.codigo,p.nombre
FROM parada p
WHERE NOT EXISTS (SELECT 1 FROM parada_bus r WHERE r.id_parada=p.id AND r.hora_llegada>=NOW()-INTERVAL 2 HOUR);

-- R.G.05 | Centralizar la gestión de los diferentes perfiles de usuario
-- RG.05 | Perfiles y contratación, sin exponer contraseñas
SELECT u.id,u.nombre,u.apellidos,u.tipo_usuario,u.fecha_registro,c.contrato,c.id_admin,b.matricula
FROM usuario u LEFT JOIN conductor c ON c.id_usuario=u.id LEFT JOIN bus b ON b.id_conductor=c.id_usuario
ORDER BY u.tipo_usuario,u.apellidos;

-- R.G.06 | Administrar el histórico de incidencias y soporte
-- RG.06 | Historial de soporte del cliente
SELECT id_cliente,id,fecha_y_hora,motivo,estado,id_admin FROM atencion_cliente
ORDER BY id_cliente, fecha_y_hora DESC;

-- R.G.07 | Registrar el historial completo de viajes y transacciones
-- RG.07 | Historial de viajes del cliente con bonobús
SELECT bo.id_cliente,v.id,v.fecha_y_hora_inicio,v.fecha_y_hora_fin,a.nombre AS origen,d.nombre AS destino,
       b.matricula,l.numero AS linea,p.metodo,p.cantidad,p.trasbordo
FROM viaje v JOIN bonobus bo ON bo.id=v.id_bonobus JOIN parada a ON a.id=v.parada_inicio LEFT JOIN parada d ON d.id=v.parada_fin
JOIN bus b ON b.id=v.id_bus LEFT JOIN linea_bus l ON l.id=b.id_linea LEFT JOIN pago p ON p.id_viaje=v.id
ORDER BY bo.id_cliente, v.fecha_y_hora_inicio DESC;

-- R.G.08 | Supervisar el estado legal y técnico de la flota
-- RG.08 | Inventario completo
SELECT id,matricula,fecha_matriculacion,fecha_proxima_itv,capacidad_maxima,id_linea,id_conductor
FROM bus ORDER BY fecha_proxima_itv;

-- R.G.09 | Gestionar las líneas y las paradas
-- RG.09 | Catálogo de líneas y cabeceras
SELECT l.id,l.numero,l.ida_y_vuelta,a.nombre AS inicio,d.nombre AS fin
FROM linea_bus l JOIN parada a ON a.id=l.parada_inicio JOIN parada d ON d.id=l.parada_fin
ORDER BY l.numero;

