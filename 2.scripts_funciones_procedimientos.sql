DELIMITER $$

-- ==========================================================
-- FUNCIONES
-- ==========================================================

-- Devuelve el orden de una parada en una línea (NULL si no pertenece a ella)
CREATE OR REPLACE FUNCTION fn_orden_parada(p_linea INT, p_parada INT)
RETURNS INT
READS SQL DATA
BEGIN
    RETURN (SELECT orden FROM parada_linea WHERE id_linea = p_linea AND id_parada = p_parada);
END$$

-- Devuelve la última parada registrada por un autobús
CREATE OR REPLACE FUNCTION fn_ultima_parada(p_bus INT)
RETURNS INT
READS SQL DATA
BEGIN
    RETURN (SELECT id_parada FROM parada_bus WHERE id_bus = p_bus
            ORDER BY hora_llegada DESC, id DESC LIMIT 1);
END$$

-- Indica si un nuevo viaje con el bonobús es trasbordo (RN.06, RN.07, RN.10)
CREATE OR REPLACE FUNCTION fn_aplica_trasbordo(p_bonobus INT, p_bus INT, p_fecha DATETIME)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_linea INT;
    DECLARE v_prev INT;
    DECLARE v_prev_linea INT;
    DECLARE v_prev_fecha DATETIME;
    DECLARE v_prev_trasbordo BOOLEAN;

    IF p_bonobus IS NULL THEN
        RETURN FALSE;
    END IF;

    SET v_linea = (SELECT id_linea FROM bus WHERE id = p_bus);
    SET v_prev = (SELECT id FROM viaje WHERE id_bonobus = p_bonobus AND fecha_y_hora_inicio <= p_fecha
                  ORDER BY fecha_y_hora_inicio DESC, id DESC LIMIT 1);

    IF v_prev IS NULL THEN
        RETURN FALSE;
    END IF;

    SET v_prev_fecha = (SELECT fecha_y_hora_inicio FROM viaje WHERE id = v_prev);
    SET v_prev_linea = (SELECT b.id_linea FROM viaje v JOIN bus b ON b.id = v.id_bus WHERE v.id = v_prev);
    SET v_prev_trasbordo = (SELECT trasbordo FROM pago WHERE id_viaje = v_prev);

    IF v_linea IS NULL
       OR v_prev_linea IS NULL
       OR v_prev_trasbordo IS NULL
       OR v_prev_trasbordo = TRUE
       OR v_prev_linea = v_linea
       OR TIMESTAMPDIFF(MINUTE, v_prev_fecha, p_fecha) >= 60 THEN
        RETURN FALSE;
    END IF;
    RETURN TRUE;
END$$

-- Devuelve el importe del viaje: 0,00 € con trasbordo o bonobús ilimitado y 0,50 € en otro caso (RN.06, RN.08)
CREATE OR REPLACE FUNCTION fn_tarifa(p_bonobus INT, p_trasbordo BOOLEAN)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    IF p_trasbordo THEN
        RETURN 0.00;
    END IF;
    IF p_bonobus IS NOT NULL AND (SELECT ilimitado FROM bonobus WHERE id = p_bonobus) THEN
        RETURN 0.00;
    END IF;
    RETURN 0.50;
END$$

-- Devuelve el importe máximo que se puede recargar sin superar 50 € (RN.03)
CREATE OR REPLACE FUNCTION fn_maximo_recargable(p_bonobus INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    IF (SELECT ilimitado FROM bonobus WHERE id = p_bonobus) THEN
        RETURN 0.00;
    END IF;
    RETURN (SELECT 50.00 - saldo FROM bonobus WHERE id = p_bonobus);
END$$

-- Devuelve el porcentaje de ocupación de un autobús
CREATE OR REPLACE FUNCTION fn_porcentaje_ocupacion(p_bus INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    RETURN (SELECT ROUND(100 * (capacidad_maxima - capacidad_restante) / capacidad_maxima, 2)
            FROM bus WHERE id = p_bus);
END$$

-- Devuelve cuántas paradas le faltan a un autobús para llegar a una parada
CREATE OR REPLACE FUNCTION fn_paradas_restantes(p_bus INT, p_parada INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_linea INT;
    DECLARE v_actual INT;
    DECLARE v_destino INT;

    SET v_linea = (SELECT id_linea FROM bus WHERE id = p_bus);
    SET v_actual = fn_orden_parada(v_linea, fn_ultima_parada(p_bus));
    SET v_destino = fn_orden_parada(v_linea, p_parada);

    IF v_actual IS NULL OR v_destino IS NULL OR v_destino <= v_actual THEN
        RETURN NULL;
    END IF;

    RETURN (SELECT COUNT(*) FROM parada_linea
            WHERE id_linea = v_linea AND orden > v_actual AND orden <= v_destino);
END$$

-- Devuelve los minutos medios del tramo que empieza en la parada con ese orden de la línea
CREATE OR REPLACE FUNCTION fn_media_tramo(p_linea INT, p_orden INT)
RETURNS DECIMAL(7,2)
READS SQL DATA
BEGIN
    DECLARE v_origen INT;
    DECLARE v_destino INT;

    SET v_origen = (SELECT id_parada FROM parada_linea WHERE id_linea = p_linea AND orden = p_orden);
    SET v_destino = (SELECT id_parada FROM parada_linea
                     WHERE id_linea = p_linea
                       AND orden = (SELECT MIN(orden) FROM parada_linea WHERE id_linea = p_linea AND orden > p_orden));

    RETURN (SELECT ROUND(AVG(TIMESTAMPDIFF(SECOND, a.hora_salida, b.hora_llegada)) / 60, 2)
            FROM parada_bus a JOIN parada_bus b ON b.id_bus = a.id_bus
            WHERE a.id_linea = p_linea AND a.id_parada = v_origen AND b.id_parada = v_destino
              AND a.hora_salida IS NOT NULL AND b.hora_llegada >= a.hora_salida
              AND b.hora_llegada = (SELECT MIN(c.hora_llegada) FROM parada_bus c
                                    WHERE c.id_bus = a.id_bus AND c.hora_llegada > a.hora_llegada));
END$$

-- Devuelve los minutos estimados para que un autobús llegue a una parada
CREATE OR REPLACE FUNCTION fn_minutos_estimados(p_bus INT, p_parada INT)
RETURNS DECIMAL(7,2)
READS SQL DATA
BEGIN
    DECLARE v_linea INT;
    DECLARE v_actual INT;
    DECLARE v_destino INT;
    DECLARE v_tramos INT;
    DECLARE v_con_media INT;

    SET v_linea = (SELECT id_linea FROM bus WHERE id = p_bus);
    SET v_actual = fn_orden_parada(v_linea, fn_ultima_parada(p_bus));
    SET v_destino = fn_orden_parada(v_linea, p_parada);

    IF v_actual IS NULL OR v_destino IS NULL OR v_destino <= v_actual THEN
        RETURN NULL;
    END IF;

    SET v_tramos = (SELECT COUNT(*) FROM parada_linea
                    WHERE id_linea = v_linea AND orden >= v_actual AND orden < v_destino);
    SET v_con_media = (SELECT COUNT(fn_media_tramo(v_linea, orden)) FROM parada_linea
                       WHERE id_linea = v_linea AND orden >= v_actual AND orden < v_destino);

    IF v_con_media < v_tramos THEN
        RETURN NULL;
    END IF;

    RETURN (SELECT SUM(fn_media_tramo(v_linea, orden)) FROM parada_linea
            WHERE id_linea = v_linea AND orden >= v_actual AND orden < v_destino);
END$$

-- Devuelve el gasto semanal medio de un bonobús en las últimas 4 semanas
CREATE OR REPLACE FUNCTION fn_gasto_semanal_medio(p_bonobus INT)
RETURNS DECIMAL(7,2)
READS SQL DATA
BEGIN
    RETURN (SELECT COALESCE(SUM(p.cantidad), 0) / 4
            FROM viaje v JOIN pago p ON p.id_viaje = v.id
            WHERE v.id_bonobus = p_bonobus AND p.metodo = 'BONOBUS'
              AND v.fecha_y_hora_inicio >= NOW() - INTERVAL 28 DAY
              AND v.fecha_y_hora_inicio < NOW());
END$$

-- ==========================================================
-- PROCEDIMIENTOS
-- ==========================================================

-- Registra un cliente y le asigna un bonobús con saldo 0
CREATE OR REPLACE PROCEDURE sp_registrar_cliente(
    IN p_nombre VARCHAR(100), IN p_apellidos VARCHAR(150), IN p_email VARCHAR(150),
    IN p_contrasena VARCHAR(255), IN p_vinculado_nfc BOOLEAN,
    OUT p_id_cliente INT, OUT p_id_bonobus INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF EXISTS (SELECT * FROM usuario WHERE email = p_email) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.14: Ya existe un usuario con ese email.';
    END IF;

    INSERT INTO usuario (nombre, apellidos, email, contrasena, tipo_usuario)
    VALUES (p_nombre, p_apellidos, p_email, SHA2(p_contrasena, 256), 'CLIENTE');
    SET p_id_cliente = LAST_INSERT_ID();

    INSERT INTO cliente (id_usuario) VALUES (p_id_cliente);
    INSERT INTO bonobus (saldo, ilimitado, vinculado_nfc, id_cliente)
    VALUES (0.00, FALSE, p_vinculado_nfc, p_id_cliente);
    SET p_id_bonobus = LAST_INSERT_ID();

    COMMIT;
END$$

-- Registra un conductor contratado por un administrador
CREATE OR REPLACE PROCEDURE sp_registrar_conductor(
    IN p_nombre VARCHAR(100), IN p_apellidos VARCHAR(150), IN p_email VARCHAR(150),
    IN p_contrasena VARCHAR(255), IN p_contrato VARCHAR(100), IN p_id_admin INT,
    OUT p_id_conductor INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF EXISTS (SELECT * FROM usuario WHERE email = p_email) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.14: Ya existe un usuario con ese email.';
    END IF;

    IF NOT EXISTS (SELECT * FROM admin WHERE id_usuario = p_id_admin) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El administrador no existe.';
    END IF;

    INSERT INTO usuario (nombre, apellidos, email, contrasena, tipo_usuario)
    VALUES (p_nombre, p_apellidos, p_email, SHA2(p_contrasena, 256), 'CONDUCTOR');
    SET p_id_conductor = LAST_INSERT_ID();

    INSERT INTO conductor (id_usuario, contrato, id_admin) VALUES (p_id_conductor, p_contrato, p_id_admin);

    COMMIT;
END$$

-- Asigna una línea y un conductor a un autobús
CREATE OR REPLACE PROCEDURE sp_asignar_bus(IN p_bus INT, IN p_linea INT, IN p_conductor INT)
BEGIN
    IF NOT EXISTS (SELECT * FROM bus WHERE id = p_bus) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El autobús no existe.';
    END IF;

    UPDATE bus SET id_linea = p_linea, id_conductor = p_conductor WHERE id = p_bus;
END$$

-- Registra la subida de un cliente con su bonobús: crea el viaje y su pago y guarda la parada
CREATE OR REPLACE PROCEDURE sp_validar_viaje_bonobus(
    IN p_bonobus INT, IN p_bus INT, IN p_parada INT, OUT p_id_viaje INT)
BEGIN
    DECLARE v_fecha DATETIME;
    DECLARE v_trasbordo BOOLEAN;
    DECLARE v_cantidad DECIMAL(5,2);
    DECLARE v_cliente INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF NOT EXISTS (SELECT * FROM bonobus WHERE id = p_bonobus) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El bonobús no existe.';
    END IF;

    SET v_fecha = NOW();
    SET v_trasbordo = fn_aplica_trasbordo(p_bonobus, p_bus, v_fecha);
    SET v_cantidad = fn_tarifa(p_bonobus, v_trasbordo);

    IF (SELECT saldo FROM bonobus WHERE id = p_bonobus) < v_cantidad THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.01: Saldo insuficiente.';
    END IF;

    INSERT INTO viaje (fecha_y_hora_inicio, parada_inicio, id_bus, id_bonobus)
    VALUES (v_fecha, p_parada, p_bus, p_bonobus);
    SET p_id_viaje = LAST_INSERT_ID();

    INSERT INTO pago (id_viaje, metodo, trasbordo, cantidad)
    VALUES (p_id_viaje, 'BONOBUS', v_trasbordo, v_cantidad);

    SET v_cliente = (SELECT id_cliente FROM bonobus WHERE id = p_bonobus);
    IF NOT EXISTS (SELECT * FROM sube_o_baja WHERE id_cliente = v_cliente AND id_parada = p_parada) THEN
        INSERT INTO sube_o_baja (id_cliente, id_parada) VALUES (v_cliente, p_parada);
    END IF;

    COMMIT;
END$$

-- Registra la subida de un viaje pagado en efectivo o con tarjeta
CREATE OR REPLACE PROCEDURE sp_pagar_viaje(
    IN p_bus INT, IN p_parada INT, IN p_metodo VARCHAR(10), OUT p_id_viaje INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_metodo NOT IN ('EFECTIVO', 'TARJETA') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El método debe ser EFECTIVO o TARJETA.';
    END IF;

    INSERT INTO viaje (fecha_y_hora_inicio, parada_inicio, id_bus, id_bonobus)
    VALUES (NOW(), p_parada, p_bus, NULL);
    SET p_id_viaje = LAST_INSERT_ID();

    INSERT INTO pago (id_viaje, metodo, trasbordo, cantidad)
    VALUES (p_id_viaje, p_metodo, FALSE, fn_tarifa(NULL, FALSE));

    COMMIT;
END$$

-- Registra la parada de bajada solicitada desde la app (RN.09)
CREATE OR REPLACE PROCEDURE sp_solicitar_parada_bajada(IN p_bonobus INT, IN p_bus INT, IN p_parada INT)
BEGIN
    DECLARE v_viaje INT;
    DECLARE v_linea INT;
    DECLARE v_orden_inicio INT;
    DECLARE v_orden_ultima INT;
    DECLARE v_orden_destino INT;

    SET v_viaje = (SELECT MAX(id) FROM viaje
                   WHERE id_bonobus = p_bonobus AND id_bus = p_bus AND fecha_y_hora_fin IS NULL);

    IF v_viaje IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.09: No hay un viaje en curso en ese autobús.';
    END IF;

    SET v_linea = (SELECT id_linea FROM bus WHERE id = p_bus);
    SET v_orden_destino = fn_orden_parada(v_linea, p_parada);
    SET v_orden_inicio = fn_orden_parada(v_linea, (SELECT parada_inicio FROM viaje WHERE id = v_viaje));
    SET v_orden_ultima = fn_orden_parada(v_linea, fn_ultima_parada(p_bus));

    IF v_orden_ultima IS NULL THEN
        SET v_orden_ultima = v_orden_inicio;
    END IF;

    IF v_orden_destino IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.05: La parada no pertenece a la línea del autobús.';
    END IF;

    IF v_orden_destino <= v_orden_ultima OR v_orden_destino <= v_orden_inicio THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.09: La parada debe ser posterior a la última superada.';
    END IF;

    UPDATE viaje SET parada_fin = p_parada WHERE id = v_viaje;
END$$

-- Finaliza un viaje en su parada de bajada y guarda la parada
CREATE OR REPLACE PROCEDURE sp_finalizar_viaje(IN p_viaje INT, IN p_parada INT)
BEGIN
    DECLARE v_bus INT;
    DECLARE v_bonobus INT;
    DECLARE v_parada_inicio INT;
    DECLARE v_parada_fin INT;
    DECLARE v_fin DATETIME;
    DECLARE v_linea INT;
    DECLARE v_cliente INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id_bus, id_bonobus, parada_inicio, parada_fin, fecha_y_hora_fin
    INTO v_bus, v_bonobus, v_parada_inicio, v_parada_fin, v_fin
    FROM viaje WHERE id = p_viaje;

    IF v_bus IS NULL OR v_fin IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El viaje no existe o ya está finalizado.';
    END IF;

    IF p_parada IS NOT NULL THEN
        SET v_parada_fin = p_parada;
    END IF;

    SET v_linea = (SELECT id_linea FROM bus WHERE id = v_bus);

    IF v_parada_fin IS NULL
       OR fn_orden_parada(v_linea, v_parada_fin) IS NULL
       OR fn_orden_parada(v_linea, v_parada_fin) <= fn_orden_parada(v_linea, v_parada_inicio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.05: La parada de fin debe ser de la línea y posterior a la de inicio.';
    END IF;

    UPDATE viaje SET parada_fin = v_parada_fin, fecha_y_hora_fin = NOW() WHERE id = p_viaje;

    IF v_bonobus IS NOT NULL THEN
        SET v_cliente = (SELECT id_cliente FROM bonobus WHERE id = v_bonobus);
        IF NOT EXISTS (SELECT * FROM sube_o_baja WHERE id_cliente = v_cliente AND id_parada = v_parada_fin) THEN
            INSERT INTO sube_o_baja (id_cliente, id_parada) VALUES (v_cliente, v_parada_fin);
        END IF;
    END IF;

    COMMIT;
END$$

-- Recarga el saldo de un bonobús (RN.03, RN.11)
CREATE OR REPLACE PROCEDURE sp_recargar_bonobus(IN p_bonobus INT, IN p_importe DECIMAL(5,2))
BEGIN
    IF NOT EXISTS (SELECT * FROM bonobus WHERE id = p_bonobus) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El bonobús no existe.';
    END IF;

    IF (SELECT ilimitado FROM bonobus WHERE id = p_bonobus) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Un bonobús ilimitado no se recarga.';
    END IF;

    IF p_importe < 5.00 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.11: La recarga mínima es de 5,00 €.';
    END IF;

    IF p_importe > fn_maximo_recargable(p_bonobus) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.03: El saldo no puede superar los 50 €.';
    END IF;

    UPDATE bonobus SET saldo = saldo + p_importe WHERE id = p_bonobus;
END$$

-- Registra la llegada de un autobús a una parada de su línea
CREATE OR REPLACE PROCEDURE sp_registrar_llegada(IN p_bus INT, IN p_parada INT, OUT p_id_paso INT)
BEGIN
    DECLARE v_linea INT;

    SET v_linea = (SELECT id_linea FROM bus WHERE id = p_bus);
    IF v_linea IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El autobús no existe o no tiene línea asignada.';
    END IF;

    INSERT INTO parada_bus (id_bus, id_linea, id_parada, hora_llegada, hora_salida)
    VALUES (p_bus, v_linea, p_parada, NOW(), NULL);
    SET p_id_paso = LAST_INSERT_ID();
END$$

-- Registra la salida de un autobús de la parada en la que está detenido
CREATE OR REPLACE PROCEDURE sp_registrar_salida(IN p_bus INT)
BEGIN
    DECLARE v_paso INT;

    SET v_paso = (SELECT MAX(id) FROM parada_bus WHERE id_bus = p_bus AND hora_salida IS NULL);
    IF v_paso IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El autobús no está detenido en ninguna parada.';
    END IF;

    UPDATE parada_bus SET hora_salida = NOW() WHERE id = v_paso;
END$$

-- Registra una incidencia notificada por un conductor sobre su autobús
CREATE OR REPLACE PROCEDURE sp_notificar_incidencia(IN p_conductor INT, IN p_motivo TEXT, OUT p_id_incidencia INT)
BEGIN
    DECLARE v_bus INT;

    SET v_bus = (SELECT id FROM bus WHERE id_conductor = p_conductor);
    IF v_bus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El conductor no tiene autobús asignado.';
    END IF;

    INSERT INTO incidencia (motivo, id_conductor, id_bus) VALUES (p_motivo, p_conductor, v_bus);
    SET p_id_incidencia = LAST_INSERT_ID();
END$$

-- Asigna una incidencia a un administrador y avanza su estado (RN.15)
CREATE OR REPLACE PROCEDURE sp_gestionar_incidencia(IN p_incidencia INT, IN p_admin INT, IN p_estado VARCHAR(20))
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_admin INT;

    SELECT estado, id_admin INTO v_estado, v_admin FROM incidencia WHERE id = p_incidencia;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: La incidencia no existe.';
    END IF;

    IF v_admin IS NOT NULL AND v_admin <> p_admin THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: La incidencia la gestiona otro administrador.';
    END IF;

    IF NOT ((v_estado = 'enviada' AND p_estado IN ('en proceso', 'solucionada'))
            OR (v_estado = 'en proceso' AND p_estado = 'solucionada')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.15: Cambio de estado no válido.';
    END IF;

    UPDATE incidencia SET estado = p_estado, id_admin = p_admin WHERE id = p_incidencia;
END$$

-- Registra una petición de atención al cliente
CREATE OR REPLACE PROCEDURE sp_crear_peticion(IN p_cliente INT, IN p_motivo TEXT, OUT p_id_peticion INT)
BEGIN
    INSERT INTO atencion_cliente (motivo, id_cliente) VALUES (p_motivo, p_cliente);
    SET p_id_peticion = LAST_INSERT_ID();
END$$

-- Asigna una petición a un administrador y avanza su estado (RN.16)
CREATE OR REPLACE PROCEDURE sp_gestionar_peticion(IN p_peticion INT, IN p_admin INT, IN p_estado VARCHAR(20))
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_admin INT;

    SELECT estado, id_admin INTO v_estado, v_admin FROM atencion_cliente WHERE id = p_peticion;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: La petición no existe.';
    END IF;

    IF v_admin IS NOT NULL AND v_admin <> p_admin THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: La petición la gestiona otro administrador.';
    END IF;

    IF NOT ((v_estado = 'en espera' AND p_estado IN ('procesando', 'finalizada'))
            OR (v_estado = 'procesando' AND p_estado = 'finalizada')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN.16: Cambio de estado no válido.';
    END IF;

    UPDATE atencion_cliente SET estado = p_estado, id_admin = p_admin WHERE id = p_peticion;
END$$

DELIMITER ;
