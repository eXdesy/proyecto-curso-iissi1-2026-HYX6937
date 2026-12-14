DELIMITER $$
-- ==========================================================
-- 1. JERARQUÍA DE USUARIOS ({Completa, disjunta})
-- ==========================================================
    
-- Se ejecuta antes de modificar un registro de la tabla usuario.
-- Impide cambiar el tipo de usuario una vez creado.
-- De esta forma, se evita que un administrador pase a ser cliente, un conductor pase a ser administrador, etc.CREATE TRIGGER trg_usuario_before_update
BEFORE UPDATE ON usuario
FOR EACH ROW
BEGIN
    IF OLD.tipo_usuario <> NEW.tipo_usuario THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: No se puede modificar el tipo_usuario una vez creado.';
    END IF;
END$$

-- Se ejecuta antes de insertar un registro en la tabla admin.
-- Comprueba que el usuario que se quiere convertir en administrador
-- tenga previamente el tipo_usuario = 'ADMIN'.
CREATE TRIGGER trg_admin_before_insert
BEFORE INSERT ON admin
FOR EACH ROW
BEGIN
    DECLARE v_tipo VARCHAR(20);
    SELECT tipo_usuario INTO v_tipo FROM usuario WHERE id = NEW.id_usuario;
    IF v_tipo IS NULL OR v_tipo <> 'ADMIN' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error Jerarquía: El usuario no tiene tipo ADMIN.';
    END IF;
END$$
    
-- Se ejecuta antes de insertar un registro en la tabla conductor.
-- Comprueba que el usuario asociado tenga el tipo CONDUCTOR.
CREATE TRIGGER trg_conductor_before_insert
BEFORE INSERT ON conductor
FOR EACH ROW
BEGIN
    DECLARE v_tipo VARCHAR(20);
    SELECT tipo_usuario INTO v_tipo FROM usuario WHERE id = NEW.id_usuario;
    IF v_tipo IS NULL OR v_tipo <> 'CONDUCTOR' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error Jerarquía: El usuario no tiene tipo CONDUCTOR.';
    END IF;
END$$

-- Se ejecuta antes de insertar un registro en la tabla cliente.
-- Comprueba que el usuario asociado tenga el tipo CLIENTE.
CREATE TRIGGER trg_cliente_before_insert
BEFORE INSERT ON cliente
FOR EACH ROW
BEGIN
    DECLARE v_tipo VARCHAR(20);
    SELECT tipo_usuario INTO v_tipo FROM usuario WHERE id = NEW.id_usuario;
    IF v_tipo IS NULL OR v_tipo <> 'CLIENTE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error Jerarquía: El usuario no tiene tipo CLIENTE.';
    END IF;
END$$

-- ==========================================================
-- 2. BONOBÚS, FLOTA E INCIDENCIAS
-- ==========================================================

-- Se ejecuta antes de eliminar un bonobús.
-- Impide eliminar un bonobús que todavía tenga saldo positivo.
CREATE TRIGGER trg_bonobus_before_delete
BEFORE DELETE ON bonobus
FOR EACH ROW
BEGIN
    IF OLD.saldo > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: No se puede eliminar un bonobús con saldo positivo.';
    END IF;
END$$
    
-- Se ejecuta antes de registrar el paso de un autobús por una parada.
-- Comprueba que el autobús esté asignado a la misma línea a la que pertenece la parada registrada.
CREATE TRIGGER trg_parada_bus_before_insert
BEFORE INSERT ON parada_bus
FOR EACH ROW
BEGIN
    DECLARE v_linea_bus INT;

    SELECT id_linea INTO v_linea_bus
    FROM bus
    WHERE id = NEW.id_bus;

    IF v_linea_bus IS NULL OR v_linea_bus <> NEW.id_linea THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error Flota: El autobús no está asignado a esa línea.';
    END IF;
END$$
    
-- Se ejecuta antes de registrar una nueva incidencia.
-- Comprueba que el conductor que comunica la incidencia esté asignado al autobús afectado.
CREATE TRIGGER trg_incidencia_before_insert
BEFORE INSERT ON incidencia
FOR EACH ROW
BEGIN
    DECLARE v_conductor_bus INT;

    SELECT id_conductor INTO v_conductor_bus
    FROM bus
    WHERE id = NEW.id_bus;

    IF v_conductor_bus IS NULL OR v_conductor_bus <> NEW.id_conductor THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error Incidencia: El conductor no está asignado a ese autobús.';
    END IF;
END$$

-- ==========================================================
-- 3. VIAJES (ITV, Aforo, Rutas y Plazas)
-- ==========================================================

-- Se ejecuta antes de registrar un nuevo viaje.
-- Comprueba que el autobús pueda realizar el viaje:
-- 1. Debe tener una línea asignada.
-- 2. Debe tener la ITV vigente.
-- 3. Debe disponer de plazas si el viaje todavía está activo.
-- 4. La parada de inicio debe pertenecer a su línea.
-- 5. La parada de destino, si está indicada, también debe pertenecer a su línea.
CREATE TRIGGER trg_viaje_before_insert
BEFORE INSERT ON viaje
FOR EACH ROW
BEGIN
    DECLARE v_cap_restante INT;
    DECLARE v_itv DATE;
    DECLARE v_linea INT;
    DECLARE v_parada_ok INT DEFAULT 0;

    SELECT capacidad_restante, fecha_proxima_itv, id_linea
    INTO v_cap_restante, v_itv, v_linea
    FROM bus
    WHERE id = NEW.id_bus;

    IF v_linea IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: El autobús no tiene ninguna línea asignada.';
    END IF;

    IF v_itv < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: El autobús tiene la ITV caducada y no puede circular.';
    END IF;

    IF NEW.fecha_y_hora_fin IS NULL AND v_cap_restante <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: El autobús está lleno (capacidad restante = 0).';
    END IF;

    SELECT COUNT(*) INTO v_parada_ok
    FROM parada_linea
    WHERE id_linea = v_linea AND id_parada = NEW.parada_inicio;

    IF v_parada_ok = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error Ruta: La parada de inicio no pertenece a la línea de este autobús.';
    END IF;

    IF NEW.parada_fin IS NOT NULL THEN
        SELECT COUNT(*) INTO v_parada_ok
        FROM parada_linea
        WHERE id_linea = v_linea AND id_parada = NEW.parada_fin;

        IF v_parada_ok = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error Ruta: La parada de destino no pertenece a la línea de este autobús.';
        END IF;
    END IF;
END$$
    
-- Se ejecuta después de insertar un nuevo viaje.
-- Si el viaje comienza sin una fecha de finalización, se considera que hay un pasajero ocupando una plaza.
-- Por tanto, se reduce en una unidad la capacidad restante del autobús.
CREATE TRIGGER trg_viaje_after_insert
AFTER INSERT ON viaje
FOR EACH ROW
BEGIN
    IF NEW.fecha_y_hora_fin IS NULL THEN
        UPDATE bus
        SET capacidad_restante = capacidad_restante - 1
        WHERE id = NEW.id_bus AND capacidad_restante > 0;
    END IF;
END$$
    
-- Se ejecuta después de modificar un viaje.
-- Cuando un viaje pasa de estar activo a estar finalizado, devuelve una plaza a la capacidad disponible del autobús.
CREATE TRIGGER trg_viaje_after_update
AFTER UPDATE ON viaje
FOR EACH ROW
BEGIN
    IF OLD.fecha_y_hora_fin IS NULL AND NEW.fecha_y_hora_fin IS NOT NULL THEN
        UPDATE bus
        SET capacidad_restante = LEAST(capacidad_maxima, capacidad_restante + 1)
        WHERE id = NEW.id_bus;
    END IF;
END$$

-- ==========================================================
-- 4. PAGOS Y TRASBORDOS (RN.06, RN.07, RN.08, RN.10, RN.13)
-- ==========================================================

-- Se ejecuta antes de registrar un pago.
-- Comprueba las condiciones del método de pago, el bonobús, el saldo disponible y las condiciones necesarias para realizar un transbordo.
CREATE TRIGGER trg_pago_before_insert
BEFORE INSERT ON pago
FOR EACH ROW
BEGIN
    DECLARE v_id_bonobus INT;
    DECLARE v_id_bus INT;
    DECLARE v_fecha_inicio DATETIME;
    DECLARE v_linea_actual INT;
    DECLARE v_saldo DECIMAL(5,2);
    DECLARE v_ilimitado BOOLEAN;

    -- Variables para analizar únicamente el viaje inmediatamente anterior
    DECLARE v_prev_linea INT DEFAULT NULL;
    DECLARE v_prev_trasbordo BOOLEAN DEFAULT NULL;
    DECLARE v_prev_fecha DATETIME DEFAULT NULL;

    SELECT id_bonobus, id_bus, fecha_y_hora_inicio
    INTO v_id_bonobus, v_id_bus, v_fecha_inicio
    FROM viaje
    WHERE id = NEW.id_viaje;

    -- RN.13: Pago con bonobús exige id_bonobus NOT NULL
    IF NEW.metodo = 'BONOBUS' AND v_id_bonobus IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error RN.13: El pago con BONOBUS requiere un bonobús asociado al viaje.';
    END IF;

    -- Solo se permiten trasbordos pagando con BONOBUS
    IF NEW.trasbordo = TRUE AND NEW.metodo <> 'BONOBUS' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Solo se permiten trasbordos pagando con BONOBUS.';
    END IF;

    IF NEW.metodo = 'BONOBUS' THEN
        SELECT saldo, ilimitado
        INTO v_saldo, v_ilimitado
        FROM bonobus
        WHERE id = v_id_bonobus;

        -- RN.07 y RN.10: Validar trasbordo contra el ÚLTIMO viaje realizado
        IF NEW.trasbordo = TRUE THEN
            SELECT id_linea INTO v_linea_actual FROM bus WHERE id = v_id_bus;

            SELECT b.id_linea, p.trasbordo, v.fecha_y_hora_inicio
            INTO v_prev_linea, v_prev_trasbordo, v_prev_fecha
            FROM viaje v
            JOIN bus b ON v.id_bus = b.id
            JOIN pago p ON p.id_viaje = v.id
            WHERE v.id_bonobus = v_id_bonobus
              AND v.id <> NEW.id_viaje
              AND v.fecha_y_hora_inicio <= v_fecha_inicio
            ORDER BY v.fecha_y_hora_inicio DESC, v.id DESC
            LIMIT 1;

            IF v_prev_linea IS NULL
               OR v_prev_trasbordo = TRUE
               OR v_prev_linea = v_linea_actual
               OR TIMESTAMPDIFF(MINUTE, v_prev_fecha, v_fecha_inicio) >= 60 THEN
                SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN.07/RN.10: No cumple condiciones de trasbordo (< 60 min, línea distinta y viaje previo pagado).';
            END IF;

            -- RN.06: En trasbordo la cantidad es 0.00
            SET NEW.cantidad = 0.00;

        ELSEIF v_ilimitado = TRUE THEN
            -- RN.08: Bonobús ilimitado paga 0.00
            SET NEW.cantidad = 0.00;

        ELSE
            IF v_saldo < 0.50 THEN
                SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error: Saldo insuficiente en el bonobús (mínimo 0.50 €).';
            END IF;
            SET NEW.cantidad = 0.50;
        END IF;
    ELSE
        SET NEW.trasbordo = FALSE;
        SET NEW.cantidad = 0.50;
    END IF;
END$$

-- Se ejecuta después de registrar correctamente un pago.
-- Si el pago se ha realizado con bonobús y tiene un importe positivo, descuenta la cantidad correspondiente del saldo disponible.
CREATE TRIGGER trg_pago_after_insert
AFTER INSERT ON pago
FOR EACH ROW
BEGIN
    DECLARE v_id_bonobus INT;

    IF NEW.metodo = 'BONOBUS' AND NEW.cantidad > 0 THEN
        SELECT id_bonobus INTO v_id_bonobus
        FROM viaje
        WHERE id = NEW.id_viaje;

        UPDATE bonobus
        SET saldo = saldo - NEW.cantidad
        WHERE id = v_id_bonobus;
    END IF;
END$$

DELIMITER ;
