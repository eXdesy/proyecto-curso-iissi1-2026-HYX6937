
-- ==========================================================
-- 1. JERARQUÍA DE USUARIOS ({Completa, disjunta})
-- ==========================================================

-- Tabla principal de usuarios.
-- Almacena los datos comunes de todos los usuarios del sistema,
-- independientemente de si son administradores, conductores o clientes.
CREATE TABLE usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_usuario ENUM('ADMIN', 'CONDUCTOR', 'CLIENTE') NOT NULL,
    CONSTRAINT uq_usuario_email UNIQUE (email) -- RN.14: email único
);

-- Tabla especializada de administradores.
-- Representa a los usuarios que tienen el rol de administrador.
CREATE TABLE admin (
    id_usuario INT PRIMARY KEY,
    CONSTRAINT fk_admin_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Tabla especializada de conductores.
-- Almacena información específica de los usuarios que trabajan como conductores.
CREATE TABLE conductor (
    id_usuario INT PRIMARY KEY,
    contrato VARCHAR(100) NOT NULL,
    id_admin INT NOT NULL, -- Admin (1) contrata Conductor (1..*)
    CONSTRAINT fk_conductor_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_conductor_admin FOREIGN KEY (id_admin)
        REFERENCES admin(id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Tabla especializada de clientes.
-- Representa a los usuarios que utilizan los servicios de transporte.
CREATE TABLE cliente (
    id_usuario INT PRIMARY KEY,
    CONSTRAINT fk_cliente_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- ==========================================================
-- 2. ATENCIÓN AL CLIENTE Y BONOBÚS
-- ==========================================================

-- Tabla de solicitudes de atención al cliente.
-- Registra las consultas, reclamaciones o solicitudes realizadas por los clientes.
CREATE TABLE atencion_cliente (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha_y_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('en espera', 'procesando', 'finalizada') NOT NULL DEFAULT 'en espera', -- RN.16
    motivo TEXT NOT NULL,
    id_cliente INT NOT NULL, -- Cliente (1) tiene (*) Atencion cliente
    id_admin INT NULL,       -- Admin (0..1) gestiona (*) Atencion cliente
    CONSTRAINT fk_atencion_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_atencion_admin FOREIGN KEY (id_admin)
        REFERENCES admin(id_usuario) ON DELETE SET NULL ON UPDATE CASCADE
);

-- Tabla de bonobuses.
-- Almacena los títulos de transporte asociados a los clientes.
-- Permite gestionar el saldo, la modalidad ilimitada y la vinculación NFC.
CREATE TABLE bonobus (
    id INT AUTO_INCREMENT PRIMARY KEY,
    saldo DECIMAL(5, 2) NOT NULL DEFAULT 0.00,
    ilimitado BOOLEAN NOT NULL DEFAULT FALSE,
    vinculado_nfc BOOLEAN NOT NULL DEFAULT FALSE,
    id_cliente INT NOT NULL, -- Cliente (1) tiene Bonobus
    CONSTRAINT fk_bonobus_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_bonobus_saldo CHECK (saldo >= 0.00 AND saldo <= 50.00) -- RN.03 y RN.12
);

-- ==========================================================
-- 3. FLOTA, LÍNEAS, PARADAS E INCIDENCIAS
-- ==========================================================

-- Tabla de paradas de autobús.
-- Almacena la información identificativa y la ubicación de cada parada.
CREATE TABLE parada (
    id INT AUTO_INCREMENT PRIMARY KEY,
    calle VARCHAR(150) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    codigo VARCHAR(50) NOT NULL,
    CONSTRAINT uq_parada_codigo UNIQUE (codigo) -- RN.14: código único
);

-- Tabla de líneas de autobús.
-- Define las diferentes líneas disponibles en el servicio de transporte.
CREATE TABLE linea_bus (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero INT NOT NULL,
    ida_y_vuelta BOOLEAN NOT NULL DEFAULT TRUE,
    parada_inicio INT NOT NULL,
    parada_fin INT NOT NULL,
    CONSTRAINT uq_linea_numero UNIQUE (numero), -- RN.14: número único
    CONSTRAINT fk_linea_parada_inicio FOREIGN KEY (parada_inicio)
        REFERENCES parada(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_linea_parada_fin FOREIGN KEY (parada_fin)
        REFERENCES parada(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Tabla de autobuses.
-- Almacena los datos técnicos y administrativos de cada vehículo de la flota.
CREATE TABLE bus (
    id INT AUTO_INCREMENT PRIMARY KEY,
    matricula VARCHAR(15) NOT NULL,
    fecha_matriculacion DATE NOT NULL,
    fecha_proxima_itv DATE NOT NULL,
    capacidad_restante INT NOT NULL,
    capacidad_maxima INT NOT NULL,
    id_conductor INT NULL, -- Conductor (0..1) conduce Bus (0..1)
    id_linea INT NULL,     -- Linea bus (0..1) tiene (*) Bus
    CONSTRAINT uq_bus_matricula UNIQUE (matricula), -- RN.14: matrícula única
    CONSTRAINT uq_bus_conductor UNIQUE (id_conductor),
    CONSTRAINT fk_bus_conductor FOREIGN KEY (id_conductor)
        REFERENCES conductor(id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_bus_linea FOREIGN KEY (id_linea)
        REFERENCES linea_bus(id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_bus_capacidad CHECK (capacidad_restante >= 0 AND capacidad_restante <= capacidad_maxima), -- RN.04
    CONSTRAINT chk_bus_itv CHECK (fecha_proxima_itv > fecha_matriculacion) -- RN.17
);

-- Tabla intermedia entre líneas y paradas.
-- Resuelve la relación muchos a muchos entre línea_bus y parada.
-- Además, permite establecer el orden en el que se recorren las paradas.
CREATE TABLE parada_linea (
    id_linea INT NOT NULL,
    id_parada INT NOT NULL,
    orden INT NOT NULL, -- Orden de la parada dentro de la línea
    PRIMARY KEY (id_linea, id_parada),
    CONSTRAINT uq_parada_linea_orden UNIQUE (id_linea, orden), -- RN.14: no hay dos paradas con el mismo orden en una línea
    CONSTRAINT fk_paradalinea_linea FOREIGN KEY (id_linea)
        REFERENCES linea_bus(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_paradalinea_parada FOREIGN KEY (id_parada)
        REFERENCES parada(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Tabla de paso de autobuses por las paradas.
-- Registra los horarios de llegada y salida de cada autobús en cada parada.
CREATE TABLE parada_bus (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_bus INT NOT NULL,
    id_linea INT NOT NULL,
    id_parada INT NOT NULL,
    hora_llegada DATETIME NOT NULL,
    hora_salida DATETIME NULL,
    CONSTRAINT fk_paradabus_bus FOREIGN KEY (id_bus)
        REFERENCES bus(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_paradabus_paradalinea FOREIGN KEY (id_linea, id_parada)
        REFERENCES parada_linea(id_linea, id_parada) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_paradabus_horas CHECK (hora_salida IS NULL OR hora_salida >= hora_llegada) -- RN.17
) ;

-- Tabla de preferencias de paradas de los clientes.
-- Relaciona clientes con las paradas que tienen asociadas como puntos de interés.
CREATE TABLE sube_o_baja (
    id_cliente INT NOT NULL,
    id_parada INT NOT NULL,
    PRIMARY KEY (id_cliente, id_parada),
    CONSTRAINT fk_subeobaja_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_subeobaja_parada FOREIGN KEY (id_parada)
        REFERENCES parada(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Tabla de incidencias.
-- Registra los problemas o averías comunicados por los conductores durante el servicio de transporte.
CREATE TABLE incidencia (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha_y_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    motivo TEXT NOT NULL,
    estado ENUM('enviada', 'en proceso', 'solucionada') NOT NULL DEFAULT 'enviada', -- RN.15
    id_conductor INT NOT NULL, -- Conductor (1) notifica (*) Incidencia
    id_bus INT NOT NULL,       -- Bus (1) tiene (*) Incidencia
    id_admin INT NULL,         -- Admin (0..1) gestiona (*) Incidencia
    CONSTRAINT fk_incidencia_conductor FOREIGN KEY (id_conductor)
        REFERENCES conductor(id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_bus FOREIGN KEY (id_bus)
        REFERENCES bus(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_incidencia_admin FOREIGN KEY (id_admin)
        REFERENCES admin(id_usuario) ON DELETE SET NULL ON UPDATE CASCADE
) ;

-- ==========================================================
-- 4. VIAJES Y PAGOS
-- ==========================================================

-- Tabla de viajes.
-- Registra los desplazamientos realizados por los clientes en los autobuses.
CREATE TABLE viaje (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha_y_hora_inicio DATETIME NOT NULL,
    fecha_y_hora_fin DATETIME NULL,
    parada_inicio INT NOT NULL,
    parada_fin INT NULL,
    id_bus INT NOT NULL,     -- Bus realiza Viaje
    id_bonobus INT NULL,     -- Bonobus (0..1) tiene (*) Viaje
    CONSTRAINT fk_viaje_parada_inicio FOREIGN KEY (parada_inicio)
        REFERENCES parada(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_viaje_parada_fin FOREIGN KEY (parada_fin)
        REFERENCES parada(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_viaje_bus FOREIGN KEY (id_bus)
        REFERENCES bus(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_viaje_bonobus FOREIGN KEY (id_bonobus)
        REFERENCES bonobus(id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_viaje_fechas CHECK (fecha_y_hora_fin IS NULL OR fecha_y_hora_fin >= fecha_y_hora_inicio) -- RN.17
    -- Nota RN.07 y RN.10: validar trasbordo (< 60 min y línea distinta al viaje anterior) en Trigger
);

-- Tabla de pagos.
-- Registra el pago correspondiente a cada viaje y su método de pago.
CREATE TABLE pago (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_viaje INT NOT NULL, -- Viaje (1) hace (1) Pago
    metodo ENUM('BONOBUS', 'EFECTIVO', 'TARJETA') NOT NULL, -- <<enumeration>> MetodoPago
    trasbordo BOOLEAN NOT NULL DEFAULT FALSE,
    cantidad DECIMAL(5, 2) NOT NULL DEFAULT 0.50,
    CONSTRAINT uq_pago_viaje UNIQUE (id_viaje),
    CONSTRAINT fk_pago_viaje FOREIGN KEY (id_viaje)
        REFERENCES viaje(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_pago_tarifa CHECK (
        (trasbordo = TRUE AND cantidad = 0.00) OR
        (trasbordo = FALSE AND cantidad IN (0.00, 0.50))
    ) 
    -- Comprueba que el importe del pago sea correcto:
    -- 1. Si es un transbordo, el importe debe ser 0,00 € (RN.06).
    -- 2. Si no es un transbordo, el importe debe ser 0,00 € o 0,50 € (RN.08).

    -- RN.08:
    -- La tarifa normal es de 0,50 €.
    -- Los viajes realizados con un bonobús ilimitado pueden ser gratuitos.
    -- Esta condición adicional se validará mediante un Trigger.

    -- RN.13:
    -- Si el método de pago es BONOBUS, el viaje asociado debe tener un bonobús asignado (id_bonobus NOT NULL).
    -- Esta condición se validará mediante un Trigger.
);
