-- SmartBus | Datos ficticios para MariaDB 11.5
-- Ejecutar una vez en el esquema vacío de prueba con las 15 tablas de GitHub.
-- No usar sobre datos reales. IDs explícitos para seguir las relaciones.
SET NAMES utf8mb4;
START TRANSACTION;

INSERT INTO usuario (id, nombre, apellidos, email, contrasena, fecha_registro, tipo_usuario) VALUES
    (1, 'Eva', 'Ríos', 'demo1@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'ADMIN'),
    (2, 'Hugo', 'Vega', 'demo2@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'ADMIN'),
    (3, 'Sonia', 'Gil', 'demo3@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CONDUCTOR'),
    (4, 'Diego', 'Cano', 'demo4@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CONDUCTOR'),
    (5, 'Lola', 'Soto', 'demo5@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CONDUCTOR'),
    (6, 'Alba', 'León', 'demo6@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (7, 'Bruno', 'Pérez', 'demo7@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (8, 'Clara', 'Ortiz', 'demo8@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (9, 'David', 'Ríos', 'demo9@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (10, 'Elena', 'Vega', 'demo10@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (11, 'Fabio', 'Gil', 'demo11@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (12, 'Gloria', 'Cano', 'demo12@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (13, 'Héctor', 'Soto', 'demo13@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (14, 'Inés', 'León', 'demo14@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (15, 'Joel', 'Pérez', 'demo15@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (16, 'Lara', 'Ortiz', 'demo16@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (17, 'Mario', 'Ríos', 'demo17@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (18, 'Nora', 'Vega', 'demo18@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (19, 'Óscar', 'Gil', 'demo19@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (20, 'Paula', 'Cano', 'demo20@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (21, 'Raúl', 'Soto', 'demo21@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (22, 'Sara', 'León', 'demo22@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (23, 'Teo', 'Pérez', 'demo23@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (24, 'Vera', 'Ortiz', 'demo24@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (25, 'Yago', 'Ríos', 'demo25@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (26, 'Zoe', 'Vega', 'demo26@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE'),
    (27, 'Lucas', 'Gil', 'demo27@example.invalid', SHA2(UUID(),256), NOW() - INTERVAL 90 DAY, 'CLIENTE');

INSERT INTO admin (id_usuario) VALUES
    (1),
    (2);

INSERT INTO conductor (id_usuario, contrato, id_admin) VALUES
    (3, 'Indefinido', 1),
    (4, 'Temporal', 1),
    (5, 'Indefinido', 2);

INSERT INTO cliente (id_usuario) VALUES
    (6),
    (7),
    (8),
    (9),
    (10),
    (11),
    (12),
    (13),
    (14),
    (15),
    (16),
    (17),
    (18),
    (19),
    (20),
    (21),
    (22),
    (23),
    (24),
    (25),
    (26),
    (27);

INSERT INTO bonobus (id, saldo, ilimitado, vinculado_nfc, id_cliente) VALUES
    (1, 0.8, 0, 1, 6),
    (2, 44, 0, 1, 7),
    (3, 48, 0, 0, 8),
    (4, 0, 1, 1, 9),
    (5, 50, 0, 1, 10),
    (6, 12.5, 0, 0, 11),
    (7, 12.5, 0, 1, 12),
    (8, 12.5, 0, 1, 13),
    (9, 12.5, 0, 0, 14),
    (10, 12.5, 0, 1, 15),
    (11, 12.5, 0, 1, 16),
    (12, 12.5, 0, 0, 17),
    (13, 12.5, 0, 1, 18),
    (14, 12.5, 0, 1, 19),
    (15, 12.5, 0, 0, 20),
    (16, 12.5, 0, 1, 21),
    (17, 12.5, 0, 1, 22),
    (18, 12.5, 0, 0, 23),
    (19, 12.5, 0, 1, 24),
    (20, 12.5, 0, 1, 25),
    (21, 12.5, 0, 0, 26),
    (22, 12.5, 0, 1, 27);

INSERT INTO parada (id, calle, nombre, codigo) VALUES
    (1, 'Calle Centro', 'Centro', 'P01'),
    (2, 'Calle Universidad', 'Universidad', 'P02'),
    (3, 'Calle Mercado', 'Mercado', 'P03'),
    (4, 'Calle Estación', 'Estación', 'P04'),
    (5, 'Calle Alameda', 'Alameda', 'P05'),
    (6, 'Calle Parque', 'Parque', 'P06'),
    (7, 'Calle Museo', 'Museo', 'P07'),
    (8, 'Calle Puerto', 'Puerto', 'P08'),
    (9, 'Calle Mirador', 'Mirador', 'P09');

INSERT INTO linea_bus (id, numero, ida_y_vuelta, parada_inicio, parada_fin) VALUES
    (1, 1, 1, 1, 4),
    (2, 2, 1, 2, 7),
    (3, 3, 1, 6, 1);

INSERT INTO parada_linea (id_linea, id_parada, orden) VALUES
    (1, 1, 1),
    (1, 2, 2),
    (1, 3, 3),
    (1, 4, 4),
    (2, 2, 1),
    (2, 5, 2),
    (2, 6, 3),
    (2, 7, 4),
    (3, 6, 1),
    (3, 3, 2),
    (3, 8, 3),
    (3, 1, 4);

INSERT INTO bus (id, matricula, fecha_matriculacion, fecha_proxima_itv, capacidad_restante, capacidad_maxima, id_conductor, id_linea) VALUES
    (1, '1001BCD', '2020-03-01', CURDATE() - INTERVAL 5 DAY, 1, 10, 3, 1),
    (2, '1002BCD', '2020-03-01', CURDATE() + INTERVAL 20 DAY, 0, 10, 4, 2),
    (3, '1003BCD', '2020-03-01', CURDATE() + INTERVAL 90 DAY, 38, 40, 5, 3);

-- Pasos en orden de registro.
-- Bus 1 en Universidad, con dos tramos de 3 minutos hasta Estación.

INSERT INTO parada_bus (id_bus, id_linea, id_parada, hora_llegada, hora_salida) VALUES
    (1, 1, 1, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:01:00')),
    (1, 1, 2, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:05:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:06:00')),
    (1, 1, 3, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:09:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:10:00')),
    (1, 1, 4, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:13:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:14:00')),
    (1, 1, 1, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:30:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:31:00')),
    (1, 1, 2, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:37:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:38:00')),
    (1, 1, 3, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:41:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:42:00')),
    (1, 1, 4, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:45:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:46:00')),
    (1, 1, 1, NOW() - INTERVAL 10 MINUTE, NOW() - INTERVAL 9 MINUTE),
    (1, 1, 2, NOW() - INTERVAL 5 MINUTE, NULL),
    (2, 2, 2, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:01:00')),
    (2, 2, 5, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:05:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:06:00')),
    (2, 2, 6, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:09:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:10:00')),
    (2, 2, 7, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:13:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:14:00')),
    (2, 2, 2, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:30:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:31:00')),
    (2, 2, 5, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:37:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:38:00')),
    (2, 2, 6, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:41:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:42:00')),
    (2, 2, 7, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:45:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:46:00')),
    (2, 2, 2, NOW() - INTERVAL 10 MINUTE, NOW() - INTERVAL 9 MINUTE),
    (2, 2, 5, NOW() - INTERVAL 5 MINUTE, NULL),
    (3, 3, 6, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:01:00')),
    (3, 3, 3, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:05:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:06:00')),
    (3, 3, 8, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:09:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:10:00')),
    (3, 3, 1, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:13:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:14:00')),
    (3, 3, 6, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:30:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:31:00')),
    (3, 3, 3, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:37:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:38:00')),
    (3, 3, 8, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:41:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:42:00')),
    (3, 3, 1, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:45:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'08:46:00')),
    (3, 3, 6, NOW() - INTERVAL 10 MINUTE, NOW() - INTERVAL 9 MINUTE),
    (3, 3, 3, NOW() - INTERVAL 5 MINUTE, NULL);

INSERT INTO sube_o_baja (id_cliente, id_parada) VALUES
    (6, 1),
    (6, 2),
    (6, 6),
    (6, 8),
    (7, 1),
    (7, 2),
    (7, 5),
    (8, 1),
    (8, 2),
    (8, 5);

INSERT INTO incidencia (fecha_y_hora, motivo, estado, id_conductor, id_bus, id_admin) VALUES
    (NOW() - INTERVAL 1 DAY, 'Retraso por obras', 'en proceso', 3, 1, 1),
    (NOW() - INTERVAL 2 DAY, 'Fallo de climatización', 'solucionada', 3, 1, 2),
    (NOW() - INTERVAL 30 MINUTE, 'Validadora sin conexión', 'enviada', 4, 2, NULL);

INSERT INTO atencion_cliente (fecha_y_hora, estado, motivo, id_cliente, id_admin) VALUES
    (NOW() - INTERVAL 1 DAY, 'en espera', 'Revisar saldo', 6, NULL),
    (NOW() - INTERVAL 2 DAY, 'procesando', 'Problema con NFC', 7, 1),
    (NOW() - INTERVAL 3 DAY, 'finalizada', 'Consulta de tarifa', 8, 2),
    (NOW() - INTERVAL 5 MINUTE, 'en espera', 'Objeto perdido', 9, NULL);

-- Viajes 1 a 10: Alba usa las tres líneas. El 9 es un trasbordo.
-- Viajes 11 y 12: posible descuento omitido. 13 y 14: exactamente 60 minutos.
-- Viajes 15 a 35: 9, 10 y 2 pasajeros a bordo respectivamente.

INSERT INTO viaje (id, fecha_y_hora_inicio, fecha_y_hora_fin, parada_inicio, parada_fin, id_bus, id_bonobus) VALUES
    (1, TIMESTAMP(CURDATE() - INTERVAL 3 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 3 DAY,'08:05:00'), 1, 2, 1, 1),
    (2, TIMESTAMP(CURDATE() - INTERVAL 4 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 4 DAY,'08:05:00'), 1, 2, 1, 1),
    (3, TIMESTAMP(CURDATE() - INTERVAL 5 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 5 DAY,'08:05:00'), 1, 2, 1, 1),
    (4, TIMESTAMP(CURDATE() - INTERVAL 6 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 6 DAY,'08:05:00'), 1, 2, 1, 1),
    (5, TIMESTAMP(CURDATE() - INTERVAL 7 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 7 DAY,'08:05:00'), 1, 2, 1, 1),
    (6, TIMESTAMP(CURDATE() - INTERVAL 8 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 8 DAY,'08:05:00'), 1, 2, 1, 1),
    (7, TIMESTAMP(CURDATE() - INTERVAL 9 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 9 DAY,'08:05:00'), 1, 2, 1, 1),
    (8, TIMESTAMP(CURDATE() - INTERVAL 10 DAY,'08:00:00'), TIMESTAMP(CURDATE() - INTERVAL 10 DAY,'08:05:00'), 1, 2, 1, 1),
    (9, TIMESTAMP(CURDATE() - INTERVAL 3 DAY,'08:40:00'), TIMESTAMP(CURDATE() - INTERVAL 3 DAY,'08:54:00'), 2, 6, 2, 1),
    (10, TIMESTAMP(CURDATE() - INTERVAL 2 DAY,'09:00:00'), TIMESTAMP(CURDATE() - INTERVAL 2 DAY,'09:10:00'), 6, 8, 3, 1),
    (11, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'09:00:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'09:05:00'), 1, 2, 1, 2),
    (12, TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'09:30:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY,'09:35:00'), 2, 5, 2, 2),
    (13, TIMESTAMP(CURDATE() - INTERVAL 2 DAY,'10:00:00'), TIMESTAMP(CURDATE() - INTERVAL 2 DAY,'10:05:00'), 1, 2, 1, 3),
    (14, TIMESTAMP(CURDATE() - INTERVAL 2 DAY,'11:00:00'), TIMESTAMP(CURDATE() - INTERVAL 2 DAY,'11:05:00'), 2, 5, 2, 3),
    (15, NOW() - INTERVAL 2 MINUTE, NULL, 2, 4, 1, 1),
    (16, NOW() - INTERVAL 2 MINUTE, NULL, 2, 3, 1, 2),
    (17, NOW() - INTERVAL 2 MINUTE, NULL, 2, 4, 1, 3),
    (18, NOW() - INTERVAL 2 MINUTE, NULL, 2, 3, 1, NULL),
    (19, NOW() - INTERVAL 2 MINUTE, NULL, 2, 4, 1, NULL),
    (20, NOW() - INTERVAL 2 MINUTE, NULL, 2, 3, 1, NULL),
    (21, NOW() - INTERVAL 2 MINUTE, NULL, 2, 4, 1, NULL),
    (22, NOW() - INTERVAL 2 MINUTE, NULL, 2, 3, 1, NULL),
    (23, NOW() - INTERVAL 2 MINUTE, NULL, 2, 4, 1, NULL),
    (24, NOW() - INTERVAL 2 MINUTE, NULL, 5, 6, 2, NULL),
    (25, NOW() - INTERVAL 2 MINUTE, NULL, 5, 7, 2, NULL),
    (26, NOW() - INTERVAL 2 MINUTE, NULL, 5, 6, 2, NULL),
    (27, NOW() - INTERVAL 2 MINUTE, NULL, 5, 7, 2, NULL),
    (28, NOW() - INTERVAL 2 MINUTE, NULL, 5, 6, 2, NULL),
    (29, NOW() - INTERVAL 2 MINUTE, NULL, 5, 7, 2, NULL),
    (30, NOW() - INTERVAL 2 MINUTE, NULL, 5, 6, 2, NULL),
    (31, NOW() - INTERVAL 2 MINUTE, NULL, 5, 7, 2, NULL),
    (32, NOW() - INTERVAL 2 MINUTE, NULL, 5, 6, 2, NULL),
    (33, NOW() - INTERVAL 2 MINUTE, NULL, 5, 7, 2, NULL),
    (34, NOW() - INTERVAL 2 MINUTE, NULL, 3, 8, 3, NULL),
    (35, NOW() - INTERVAL 2 MINUTE, NULL, 3, 1, 3, NULL);

INSERT INTO pago (id_viaje, metodo, trasbordo, cantidad) VALUES
    (1, 'BONOBUS', 0, '0.50'),
    (2, 'BONOBUS', 0, '0.50'),
    (3, 'BONOBUS', 0, '0.50'),
    (4, 'BONOBUS', 0, '0.50'),
    (5, 'BONOBUS', 0, '0.50'),
    (6, 'BONOBUS', 0, '0.50'),
    (7, 'BONOBUS', 0, '0.50'),
    (8, 'BONOBUS', 0, '0.50'),
    (9, 'BONOBUS', 1, '0.00'),
    (10, 'BONOBUS', 0, '0.50'),
    (11, 'BONOBUS', 0, '0.50'),
    (12, 'BONOBUS', 0, '0.50'),
    (13, 'BONOBUS', 0, '0.50'),
    (14, 'BONOBUS', 0, '0.50'),
    (15, 'BONOBUS', 0, '0.50'),
    (16, 'BONOBUS', 0, '0.50'),
    (17, 'BONOBUS', 0, '0.50'),
    (18, 'EFECTIVO', 0, '0.50'),
    (19, 'EFECTIVO', 0, '0.50'),
    (20, 'EFECTIVO', 0, '0.50'),
    (21, 'EFECTIVO', 0, '0.50'),
    (22, 'EFECTIVO', 0, '0.50'),
    (23, 'EFECTIVO', 0, '0.50'),
    (24, 'EFECTIVO', 0, '0.50'),
    (25, 'EFECTIVO', 0, '0.50'),
    (26, 'EFECTIVO', 0, '0.50'),
    (27, 'EFECTIVO', 0, '0.50'),
    (28, 'TARJETA', 0, '0.50'),
    (29, 'TARJETA', 0, '0.50'),
    (30, 'TARJETA', 0, '0.50'),
    (31, 'TARJETA', 0, '0.50'),
    (32, 'TARJETA', 0, '0.50'),
    (33, 'TARJETA', 0, '0.50'),
    (34, 'TARJETA', 0, '0.50'),
    (35, 'TARJETA', 0, '0.50');

COMMIT;
