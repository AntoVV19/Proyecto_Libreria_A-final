-- ============================================================
-- Creación del Esquema
-- ============================================================
DROP DATABASE IF EXISTS libreria_Expo_Final_db;

CREATE DATABASE libreria_Expo_Final_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE libreria_Expo_Final_db;


-- ==========================================================================================
-- CAPITULO 1: Diseño y Base de Datos / Creacion de Tablas Base e Intermedias y Alter Table
-- ==========================================================================================

-- ------------------------------------------------------------
-- TABLA: empleados
-- ------------------------------------------------------------
CREATE TABLE empleados (
    id_empleado INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    dni VARCHAR(8) NOT NULL UNIQUE,
    codigo_empleado VARCHAR(20) NOT NULL UNIQUE,
    cargo VARCHAR(50) NOT NULL DEFAULT 'EMPLEADO',
    salario DECIMAL(10,2) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    fecha_ingreso DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_empleado),
    CONSTRAINT chk_salario_emp CHECK (salario > 0),
    CONSTRAINT chk_activo_emp CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA: usuarios de la aplicación (contraseñas BCrypt)
-- ------------------------------------------------------------
CREATE TABLE usuarios (
    id_usuario INT NOT NULL AUTO_INCREMENT,
    id_empleado INT NULL UNIQUE,
    username VARCHAR(50) NOT NULL UNIQUE,
    nombre_completo VARCHAR(150) NOT NULL,
    rol ENUM('ADMINISTRADOR', 'EMPLEADO') NOT NULL DEFAULT 'EMPLEADO',
    es_activo TINYINT(1) NOT NULL DEFAULT 1,
    password_hash VARCHAR(60) NOT NULL,
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_usuario),
    CONSTRAINT chk_usuario_activo CHECK (es_activo IN (0, 1)),
    CONSTRAINT fk_usuario_empleado FOREIGN KEY (id_empleado)
        REFERENCES empleados (id_empleado)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA: proveedor
-- ------------------------------------------------------------
CREATE TABLE proveedor (
    id_proveedor INT NOT NULL AUTO_INCREMENT,
    razon_social VARCHAR(150) NOT NULL,
    ruc VARCHAR(20) NOT NULL UNIQUE,
    direccion VARCHAR(200) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (id_proveedor),
    CONSTRAINT chk_proveedor_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA: categorias
-- ------------------------------------------------------------
CREATE TABLE categorias (
    id_categoria INT NOT NULL AUTO_INCREMENT,
    nombre_categoria VARCHAR(50) NOT NULL,
    descripcion VARCHAR(200) NULL,
    CONSTRAINT PK_categorias PRIMARY KEY (id_categoria),
    CONSTRAINT UQ_categorias_nombre UNIQUE (nombre_categoria)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA: marcas de libros y útiles
-- ------------------------------------------------------------
CREATE TABLE marcas (
    id_marca INT NOT NULL AUTO_INCREMENT,
    nombre_marca VARCHAR(80) NOT NULL UNIQUE,
    PRIMARY KEY (id_marca)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA: productos
-- ------------------------------------------------------------
CREATE TABLE productos (
    id_producto INT NOT NULL AUTO_INCREMENT,
    id_categoria INT NOT NULL,
    id_marca INT NULL,
    titulo VARCHAR(100) NOT NULL,
    autor VARCHAR(50) NULL,
    precio_venta DECIMAL(10,2) NOT NULL,
    stock_disponible INT NOT NULL DEFAULT 0,
    fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id_producto),
    CONSTRAINT chk_precio_venta CHECK (precio_venta > 0),
    CONSTRAINT chk_stock CHECK (stock_disponible >= 0)
) ENGINE=InnoDB;

CREATE TABLE lotes (
    id_lote INT NOT NULL AUTO_INCREMENT,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    fecha_ingreso DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_vencimiento DATE NULL,
    referencia VARCHAR(100) NULL,
    estado VARCHAR(10) NOT NULL DEFAULT 'ACTIVO',
    PRIMARY KEY (id_lote),
    CONSTRAINT chk_lote_cantidad CHECK (cantidad >= 0),
    CONSTRAINT chk_lote_estado CHECK (estado IN ('ACTIVO', 'ANULADO')),
    CONSTRAINT fk_lote_producto FOREIGN KEY (id_producto)
        REFERENCES productos (id_producto)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA: metodos_pago
-- ------------------------------------------------------------
CREATE TABLE metodos_pago (
    id_metodo_pago INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(30) NOT NULL UNIQUE,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (id_metodo_pago),
    CONSTRAINT chk_metodo_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA: ventas
-- ------------------------------------------------------------
CREATE TABLE ventas (
    id_venta INT NOT NULL AUTO_INCREMENT,
    cliente_nombre VARCHAR(150) NOT NULL DEFAULT 'Público general',
    cliente_dni VARCHAR(15) NULL,
    id_empleado INT NOT NULL,
    fecha_venta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_venta DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    estado_venta VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE',
    metodo_pago VARCHAR(30) NOT NULL,
    PRIMARY KEY (id_venta),
    CONSTRAINT chk_total_venta CHECK (total_venta >= 0),
    CONSTRAINT chk_estado_venta CHECK (estado_venta IN ('PENDIENTE', 'COMPLETADA', 'CANCELADA'))
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA INTERMEDIA: detalle_venta
-- ------------------------------------------------------------
CREATE TABLE detalle_venta (
    id_detalle INT NOT NULL AUTO_INCREMENT,
    id_venta INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_detalle),
    CONSTRAINT chk_cantidad_dv CHECK (cantidad > 0),
    CONSTRAINT chk_precio_unitario_dv CHECK (precio_unitario > 0)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLA INTERMEDIA: producto_proveedor
-- ------------------------------------------------------------
CREATE TABLE producto_proveedor (
    id_prod_prov INT NOT NULL AUTO_INCREMENT,
    id_producto INT NOT NULL,
    id_proveedor INT NOT NULL,
    fecha_acuerdo DATE NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id_prod_prov),
    CONSTRAINT uq_prod_prov UNIQUE (id_producto, id_proveedor)
) ENGINE=InnoDB;


-- ALTER TABLE --
ALTER TABLE ventas
    ADD CONSTRAINT fk_ventas_empleados
    FOREIGN KEY (id_empleado) REFERENCES empleados (id_empleado)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

ALTER TABLE detalle_venta
    ADD CONSTRAINT fk_detalle_ventas
    FOREIGN KEY (id_venta) REFERENCES ventas (id_venta)
    ON DELETE CASCADE
    ON UPDATE CASCADE;

ALTER TABLE detalle_venta
    ADD CONSTRAINT fk_detalle_productos
    FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

ALTER TABLE producto_proveedor
    ADD CONSTRAINT fk_prodprov_productos
    FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

ALTER TABLE producto_proveedor
    ADD CONSTRAINT fk_prodprov_proveedor
    FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

ALTER TABLE productos
    ADD CONSTRAINT FK_productos_categorias
    FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT;

ALTER TABLE productos
    ADD CONSTRAINT fk_productos_marcas
    FOREIGN KEY (id_marca) REFERENCES marcas (id_marca)
    ON DELETE SET NULL ON UPDATE CASCADE;


-- ============================================================
-- Agregacion de Datos
-- ============================================================

INSERT INTO empleados (nombre, apellidos, dni, codigo_empleado, cargo, salario, activo) VALUES
('Ana', 'Martínez León', '98802311', 'EMP-001', 'EMPLEADO', 1800.00, 1),
('Pedro', 'Salas Mendoza', '91100208', 'EMP-002', 'EMPLEADO', 2200.00, 1),
('Rosa', 'Quispe Herrera', '94300114', 'EMP-003', 'EMPLEADO', 3200.00, 1),
('Diego', 'Navarro Paredes', '99921054', 'EMP-004', 'EMPLEADO', 2100.00, 1),
('Alma', 'Mena Hidalgo', '90012766', 'EMP-005', 'EMPLEADO', 1100.00, 1),
('Peter', 'Salazar Moncada', '93730401', 'EMP-006', 'EMPLEADO', 1300.00, 1),
('Rosaura', 'Fernandez Tiparra', '90103022', 'EMP-007', 'EMPLEADO', 3000.00, 1),
('Katherine', 'Linares Olivera', '91123300', 'EMP-008', 'EMPLEADO', 1250.00, 1),
('Celeste', 'Bonilla de la Cruz', '99332276', 'EMP-009', 'EMPLEADO', 1120.00, 1),
('Rodrigo', 'Rodrigues Jaramillo', '92004677', 'EMP-010', 'EMPLEADO', 2500.00, 1),
('Dalton', 'Fernandez de Cordoba', '98802030', 'EMP-011', 'ADMINISTRADOR', 3100.00, 1),
('Luis', 'Cruz Valdivia', '94530100', 'EMP-012', 'EMPLEADO', 1800.00, 1),
('Carolina', 'Gómez Herrera', '94450121', 'EMP-013', 'EMPLEADO', 1700.00, 1),
('Jorge', 'Soto Ramírez', '96600082', 'EMP-014', 'EMPLEADO', 3200.00, 1);

INSERT INTO proveedor (razon_social, ruc, direccion, telefono, email, activo) VALUES
('Editorial Alfa SAC', '20111111111', 'Av. Lima 123', '914495566', 'contacto@alfa.com', 1),
('Distribuidora Andina SAC', '20222222222', 'Jr. Cusco 456', '915156677', 'ventas@andina.com', 1),
('Libros Globales EIRL', '20333333333', 'Av. Arequipa 789', '916267788', 'info@globales.com', 1),
('Tecnología Educativa SAC', '20444444444', 'Calle Norte 321', '915778899', 'soporte@tecedu.com', 1),
('Importadora Cultural SAC', '20555555555', 'Av. Primavera 456', '014112233', 'ventas@importadora.com', 1),
('Editorial Horizonte SAC', '20666666666', 'Jr. Los Pinos 123', '015223344', 'contacto@horizonte.com', 1);

INSERT INTO categorias (nombre_categoria, descripcion) VALUES
('Novela', 'Obras literarias de ficción'),
('Programación', 'Libros sobre lenguajes y desarrollo de software'),
('Aprendizaje', 'Libros científicos y académicos'),
('Utiles Escolares', 'Productos variados para Estudiantes');

INSERT INTO marcas (nombre_marca) VALUES
('Editorial Alfa'), ('Distribuidora Andina'), ('Genérica');

INSERT INTO productos (id_categoria, titulo, autor, precio_venta, stock_disponible) VALUES
(1, 'Cien Años de Soledad', 'Gabriel García Márquez', 65.90, 25),
(1, 'Don Quijote de la Mancha', 'Miguel de Cervantes', 80.50, 15),
(2, 'Clean Code', 'Robert C. Martin', 120.00, 10),
(2, 'Estructuras de Datos en Java', 'Mark Allen Weiss', 95.00, 18),
(4, 'Agenda Escolar 2026', NULL, 18.50, 40),
(4, 'Cuaderno Profesional A4', NULL, 12.00, 60),
(4, 'Hojas Bond A4 (paquete x500 hojas)', NULL, 17.20, 20),
(3, 'La psicologia del dinero', 'Morgan Housel', 79.90, 10),
(1, 'Romeo y Julieta', 'William Shakespeare', 53.00, 12),
(1, 'La metamorfosis', 'Franz Kafka', 30.00, 8),
(4, 'Temperas escarchadas (x6 unidades)', NULL, 12.00, 15),
(4, 'Plumon delgado (x6 unidades)', NULL, 6.60, 10),
(4, 'Goma liquida (250g)', NULL, 3.20, 12),
(2, 'Introducción a Python', 'Eric Matthes', 95.00, 18),
(3, 'Álgebra Lineal', 'Howard Anton', 88.50, 12),
(4, 'Lapiceros Azules x10', NULL, 15.90, 50),
(4, 'Resaltadores x5', NULL, 22.50, 30),
(4, 'Diccionario Español', 'Larousse', 65.00, 20),
(4, 'Cuaderno cuadriculado x72hojas', NULL, 3.50, 25),
(1, 'El Mundo Mágico', 'José María Arguedas', 49.00, 10);

INSERT INTO lotes (id_producto, cantidad, referencia)
SELECT id_producto, stock_disponible, 'Stock inicial'
FROM productos
WHERE stock_disponible > 0;

INSERT INTO producto_proveedor (id_producto, id_proveedor, fecha_acuerdo) VALUES
(1, 1, '2026-01-10'), (2, 1, '2026-01-12'), (3, 3, '2026-01-15'),
(4, 3, '2026-01-18'), (5, 2, '2026-01-20'), (6, 2, '2026-01-20'),
(3, 4, '2026-02-01'), (10, 3, '2026-02-14'), (9, 3, '2026-03-17'),
(7, 2, '2026-04-10'), (12, 3, '2026-05-18'), (8, 3, '2026-07-19'),
(13, 1, '2026-08-11'), (8, 4, '2026-10-22'), (11, 1, '2026-12-05'),
(14, 5, '2026-06-01'), (15, 6, '2026-06-12'), (16, 5, '2026-01-03'),
(17, 6, '2026-06-04'), (18, 5, '2026-11-05');

INSERT INTO metodos_pago (nombre, activo) VALUES
('EFECTIVO', 1),
('YAPE', 1),
('PLIN', 1),
('TARJETA', 1);

INSERT INTO ventas (cliente_nombre, cliente_dni, id_empleado, fecha_venta, total_venta, estado_venta, metodo_pago) VALUES
('Juan Pérez Gómez', '98327615', 1, '2026-03-01 10:15:00', 89.90, 'COMPLETADA', 'TARJETA'),
('María Torres Silva', '99128761', 2, '2026-03-02 11:30:00', 120.00, 'COMPLETADA', 'YAPE'),
('Carlos Rojas Díaz', '98732155', 2, '2026-03-03 16:20:00', 55.50, 'COMPLETADA', 'EFECTIVO'),
('Lucía Fernández Ruiz', '92216573', 8, '2026-03-05 09:45:00', 161.00, 'PENDIENTE', 'TARJETA'),
('Andrés Vega Castillo', '91166722', 1, '2026-03-06 18:10:00', 95.00, 'CANCELADA', 'EFECTIVO'),
('Ximena Obledo Jimenez', '91012156', 1, '2026-03-11 10:15:00', 34.40, 'COMPLETADA', 'TARJETA'),
('Mercedes Terrones Perez', '90320877', 2, '2026-04-02 11:30:00', 319.60, 'COMPLETADA', 'EFECTIVO'),
('Gael Fernandez Rivera', '99017265', 4, '2026-04-03 16:20:00', 53.00, 'COMPLETADA', 'EFECTIVO'),
('Stephano Alvarez de la Piedra', '91288698', 4, '2026-01-05 09:45:00', 60.00, 'PENDIENTE', 'TARJETA'),
('Amelia Vega del Pilar', '98993309', 1, '2026-05-06 18:10:00', 12.00, 'COMPLETADA', 'PLIN'),
('Sonia Ubillus Lopez', '97732054', 5, '2026-05-16 19:10:00', 13.20, 'COMPLETADA', 'EFECTIVO'),
('Rocio Ramirez Peralta', '91102377', 6, '2026-06-10 18:40:00', 3.20, 'CANCELADA', 'YAPE'),
('Mercedes Terrones Perez', '90320877', 9, '2026-06-09 17:40:00', 240.00, 'PENDIENTE', 'YAPE'),
('Amelia Vega del Pilar', '98993309', 9, '2026-07-07 18:30:00', 18.50, 'PENDIENTE', 'TARJETA'),
('Ximena Obledo Jimenez', '91012156', 5, '2026-07-17 20:05:00', 241.50, 'PENDIENTE', 'TARJETA'),
('Mercedes Terrones Perez', '90320877', 5, '2026-08-23 13:15:00', 131.80, 'PENDIENTE', 'PLIN'),
('Sonia Ubillus Lopez', '97732054', 6, '2026-10-10 09:30:00', 95.00, 'COMPLETADA', 'EFECTIVO'),
('Miguel Castillo Rojas', '93055421', 12, '2026-11-01 09:30:00', 95.00, 'CANCELADA', 'TARJETA'),
('Patricia Núñez Salazar', '92776008', 13, '2026-11-02 10:15:00', 88.50, 'COMPLETADA', 'EFECTIVO'),
('Fernando Ortega Paredes', '90064451', 8, '2026-11-03 11:45:00', 31.80, 'PENDIENTE', 'PLIN'),
('Valeria Mendoza Torres', '96601410', 12, '2026-12-04 15:20:00', 65.00, 'CANCELADA', 'EFECTIVO'),
('José Luna Cabrera', '94420654', 13, '2026-12-05 16:10:00', 60.90, 'COMPLETADA', 'PLIN');

INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario, subtotal) VALUES
(1, 1, 1, 65.90, 65.90), (1, 6, 2, 12.00, 24.00),
(2, 3, 1, 120.00, 120.00),
(3, 5, 3, 18.50, 55.50),
(4, 2, 2, 80.50, 161.00),
(5, 4, 1, 95.00, 95.00),
(6, 7, 2, 17.20, 34.40),
(7, 8, 4, 79.90, 319.60),
(8, 9, 1, 53.00, 53.00),
(9, 10, 2, 30.00, 60.00),
(10, 11, 1, 12.00, 12.00),
(11, 12, 2, 6.60, 13.20),
(12, 13, 1, 3.20, 3.20),
(13, 3, 2, 120.00, 240.00),
(14, 5, 1, 18.50, 18.50),
(15, 2, 3, 80.50, 241.50),
(16, 1, 2, 65.90, 131.80),
(17, 4, 1, 95.00, 95.00),
(18, 14, 1, 95.00, 95.00),
(19, 15, 1, 88.50, 88.50),
(20, 16, 2, 15.90, 31.80),
(21, 18, 1, 65.00, 65.00),
(22, 17, 2, 22.50, 45.00),
(22, 16, 1, 15.90, 15.90);


-- ==================================================
-- CAPITULO 2: Capa de Seguridad (DCL) / Rol y Logins
-- ==================================================

DROP USER IF EXISTS 'usr_admin'@'localhost';
DROP USER IF EXISTS 'usr_cajero1'@'localhost';
DROP USER IF EXISTS 'usr_cajero2'@'localhost';
DROP ROLE IF EXISTS 'ROL_Cajero';

-- Perfiles de Identidad --
CREATE USER 'usr_admin'@'localhost' IDENTIFIED BY 'Adm1n#Libreria2026!';
CREATE USER 'usr_cajero1'@'localhost' IDENTIFIED BY 'Vend3dor1$Expo2026';
CREATE USER 'usr_cajero2'@'localhost' IDENTIFIED BY 'Vend3dor2$Expo2026';

-- Permisos completos para la app sobre la base de datos --
GRANT ALL PRIVILEGES ON libreria_Expo_Final_db.* TO 'usr_admin'@'localhost';

-- Creacion de ROL --
CREATE ROLE 'ROL_Cajero';

-- Asignacion de privilegios al ROL --
GRANT SELECT ON libreria_Expo_Final_db.productos TO 'ROL_Cajero';
GRANT INSERT ON libreria_Expo_Final_db.ventas TO 'ROL_Cajero';

-- Asignacion de cajeros al ROL --
GRANT 'ROL_Cajero' TO 'usr_cajero1'@'localhost';
GRANT 'ROL_Cajero' TO 'usr_cajero2'@'localhost';

-- Eliminacion de usuario cajero2 --
DROP USER IF EXISTS 'usr_cajero2'@'localhost';


-- =================================================================
-- CAPITULO 3: Capa de Automatizacion / Procedimientos Almacenados
-- =================================================================

DELIMITER $$

CREATE PROCEDURE usp_RegistrarEmpleadoNuevo(
    IN p_nombre VARCHAR(50),
    IN p_apellidos VARCHAR(100),
    IN p_dni VARCHAR(8),
    IN p_codigo_empleado VARCHAR(20),
    IN p_cargo VARCHAR(50),
    IN p_salario DECIMAL(10,2),
    IN p_activo TINYINT(1)
)
BEGIN
    DECLARE v_nuevo_id INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'ADVERTENCIA: Falló el registro del nuevo empleado por reglas de validación' AS Mensaje;
        RESIGNAL;
    END;

    INSERT INTO empleados (nombre, apellidos, dni, codigo_empleado, cargo, salario, activo)
    VALUES (p_nombre, p_apellidos, p_dni, p_codigo_empleado, p_cargo, p_salario, p_activo);

    SET v_nuevo_id = LAST_INSERT_ID();

    SELECT
        v_nuevo_id AS `ID Generado`,
        'Sistema: Nuevo empleado registrado exitosamente' AS `Mensaje`;
END$$


CREATE PROCEDURE usp_registrar_venta(
    IN p_cliente_nombre VARCHAR(150),
    IN p_id_empleado INT,
    IN p_fecha_venta DATETIME,
    IN p_total_venta DECIMAL(12,2),
    IN p_estado_venta VARCHAR(20),
    IN p_metodo_pago VARCHAR(30),
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_precio_unitario DECIMAL(10,2)
)
BEGIN
    DECLARE v_id_venta_generada INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF (SELECT COUNT(*) FROM information_schema.INNODB_TRX
            WHERE trx_mysql_thread_id = CONNECTION_ID()) > 0 THEN
            ROLLBACK;
            SELECT 'Sistema de Seguridad: Transaccion cancelada por errores de consistencia' AS `Mensaje`;
        END IF;
        RESIGNAL;
    END;

    START TRANSACTION;

        INSERT INTO ventas (cliente_nombre, id_empleado, fecha_venta, total_venta, estado_venta, metodo_pago)
        VALUES (COALESCE(NULLIF(TRIM(p_cliente_nombre), ''), 'Público general'), p_id_empleado, p_fecha_venta, p_total_venta, p_estado_venta, p_metodo_pago);

        SET v_id_venta_generada = LAST_INSERT_ID();

        INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario, subtotal)
        VALUES (v_id_venta_generada, p_id_producto, p_cantidad, p_precio_unitario, p_cantidad * p_precio_unitario);

    COMMIT;

    SELECT
        v_id_venta_generada AS `ID Generada`,
        'Venta registrada correctamente' AS `Mensaje`;
END$$

CREATE PROCEDURE sp_obtener_usuario_por_username(
    IN p_username VARCHAR(50)
)
BEGIN
    SELECT id_usuario, username, nombre_completo, rol, es_activo, password_hash
    FROM usuarios
    WHERE username = p_username
    LIMIT 1;
END$$

CREATE PROCEDURE sp_autenticar(IN p_username VARCHAR(50))
BEGIN
    SELECT id_usuario, id_empleado, username, nombre_completo, rol, es_activo, password_hash
    FROM usuarios
    WHERE username = p_username
    LIMIT 1;
END$$

CREATE PROCEDURE sp_crear_categoria(
    IN p_nombre VARCHAR(50),
    IN p_descripcion VARCHAR(200),
    OUT p_id_categoria INT
)
BEGIN
    INSERT INTO categorias (nombre_categoria, descripcion)
    VALUES (p_nombre, p_descripcion);
    SET p_id_categoria = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_crear_marca(
    IN p_nombre VARCHAR(80),
    OUT p_id_marca INT
)
BEGIN
    INSERT INTO marcas (nombre_marca) VALUES (p_nombre);
    SET p_id_marca = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_insertar_prod(
    IN p_id_categoria INT,
    IN p_id_marca INT,
    IN p_titulo VARCHAR(100),
    IN p_autor VARCHAR(50),
    IN p_precio DECIMAL(10,2),
    OUT p_id_producto INT
)
BEGIN
    INSERT INTO productos
        (id_categoria, id_marca, titulo, autor, precio_venta, stock_disponible)
    VALUES (p_id_categoria, p_id_marca, p_titulo, p_autor, p_precio, 0);
    SET p_id_producto = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_actualizar_prod(
    IN p_id_categoria INT,
    IN p_id_marca INT,
    IN p_titulo VARCHAR(100),
    IN p_autor VARCHAR(50),
    IN p_precio DECIMAL(10,2),
    IN p_id_producto INT
)
BEGIN
    UPDATE productos
    SET id_categoria = p_id_categoria,
        id_marca = p_id_marca,
        titulo = p_titulo,
        autor = p_autor,
        precio_venta = p_precio
    WHERE id_producto = p_id_producto;
END$$

CREATE PROCEDURE sp_eliminar_prod(IN p_id_producto INT)
BEGIN
    DELETE FROM productos WHERE id_producto = p_id_producto;
END$$

CREATE PROCEDURE sp_ingreso_stock(
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_fecha_vencimiento DATE,
    IN p_referencia VARCHAR(100),
    OUT p_id_lote INT
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_existe = 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT id_producto INTO v_existe
    FROM productos WHERE id_producto = p_id_producto FOR UPDATE;
    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;

    INSERT INTO lotes (id_producto, cantidad, fecha_vencimiento, referencia)
    VALUES (p_id_producto, p_cantidad, p_fecha_vencimiento, p_referencia);
    SET p_id_lote = LAST_INSERT_ID();

    UPDATE productos
    SET stock_disponible = stock_disponible + p_cantidad
    WHERE id_producto = p_id_producto;
    COMMIT;
END$$

CREATE PROCEDURE sp_registrar_venta(
    IN p_cliente_nombre VARCHAR(150),
    IN p_cliente_dni VARCHAR(15),
    IN p_id_empleado INT,
    IN p_metodo_pago VARCHAR(30),
    IN p_detalles JSON,
    OUT p_id_venta INT
)
BEGIN
    DECLARE v_producto INT DEFAULT 0;
    DECLARE v_cantidad INT DEFAULT 0;
    DECLARE v_stock INT DEFAULT 0;
    DECLARE v_precio DECIMAL(10,2) DEFAULT 0;
    DECLARE v_subtotal DECIMAL(12,2) DEFAULT 0;
    DECLARE v_total DECIMAL(12,2) DEFAULT 0;
    DECLARE v_fin INT DEFAULT 0;
    DECLARE v_tiene_detalles INT DEFAULT 0;
    DECLARE cur_detalles CURSOR FOR
        SELECT detalle.id_producto, detalle.cantidad
        FROM JSON_TABLE(
            p_detalles,
            '$[*]' COLUMNS (
                id_producto INT PATH '$.id_producto',
                cantidad INT PATH '$.cantidad'
            )
        ) AS detalle;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    INSERT INTO ventas
        (cliente_nombre, cliente_dni, id_empleado, fecha_venta, total_venta, estado_venta, metodo_pago)
    VALUES (
        COALESCE(NULLIF(TRIM(p_cliente_nombre), ''), 'Público general'),
        NULLIF(TRIM(p_cliente_dni), ''),
        p_id_empleado,
        NOW(),
        0,
        'COMPLETADA',
        p_metodo_pago
    );
    SET p_id_venta = LAST_INSERT_ID();

    OPEN cur_detalles;
    procesar_detalles: LOOP
        FETCH cur_detalles INTO v_producto, v_cantidad;
        IF v_fin = 1 THEN LEAVE procesar_detalles; END IF;
        SET v_tiene_detalles = 1;
        IF v_cantidad <= 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cantidad inválida';
        END IF;
        SELECT precio_venta, stock_disponible INTO v_precio, v_stock
        FROM productos WHERE id_producto = v_producto FOR UPDATE;
        IF v_fin = 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
        END IF;
        IF v_stock < v_cantidad THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente';
        END IF;

        SET v_fin = 0;
        SET v_subtotal = v_precio * v_cantidad;
        SET v_total = v_total + v_subtotal;
        INSERT INTO detalle_venta
            (id_venta, id_producto, cantidad, precio_unitario, subtotal)
        VALUES (p_id_venta, v_producto, v_cantidad, v_precio, v_subtotal);
        UPDATE productos
        SET stock_disponible = stock_disponible - v_cantidad
        WHERE id_producto = v_producto;
        SET v_fin = 0;
    END LOOP;
    CLOSE cur_detalles;
    IF v_tiene_detalles = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta requiere detalles';
    END IF;
    UPDATE ventas SET total_venta = v_total WHERE id_venta = p_id_venta;
    COMMIT;
END$$

DELIMITER ;


-- =================================================================
-- CAPITULO 4: Capa de Reportes y Consultas / Vistas y USP
-- =================================================================

CREATE VIEW uv_reporte_ventas AS
SELECT
    v.id_venta AS `N° Venta`,
    v.cliente_nombre AS `Cliente`,
    CONCAT(e.nombre, ' ', e.apellidos) AS `Vendedor`,
    p.titulo AS `Productos`,
    dv.cantidad AS `Cantidad`,
    v.estado_venta AS `Estado`,
    dv.precio_unitario AS `Precio Unitario`,
    (dv.cantidad * dv.precio_unitario) AS `Subtotal`,
    v.total_venta AS `Total Venta`,
    v.fecha_venta AS `Fecha`
FROM ventas v
INNER JOIN empleados e ON v.id_empleado = e.id_empleado
INNER JOIN detalle_venta dv ON v.id_venta = dv.id_venta
INNER JOIN productos p ON dv.id_producto = p.id_producto;

GRANT SELECT ON libreria_Expo_Final_db.uv_reporte_ventas TO 'usr_admin'@'localhost';

-- Vista para operador temporal --
CREATE VIEW uv_operador_consultas_temporal AS
SELECT
    v.id_venta AS `N° Venta`,
    v.cliente_nombre AS `Cliente`,
    CONCAT(e.nombre, ' ', e.apellidos) AS `Empleado`,
    e.cargo AS `Cargo`,
    p.titulo AS `Productos`,
    dv.cantidad AS `Cantidad`,
    dv.precio_unitario AS `Precio Venta`,
    (dv.cantidad * dv.precio_unitario) AS `Subtotal`,
    v.metodo_pago AS `Método Pago`,
    v.estado_venta AS `Estado`,
    v.fecha_venta AS `Fecha`
FROM ventas v
INNER JOIN empleados e ON v.id_empleado = e.id_empleado
INNER JOIN detalle_venta dv ON v.id_venta = dv.id_venta
INNER JOIN productos p ON dv.id_producto = p.id_producto;

DROP USER IF EXISTS 'usr_operador_temp'@'localhost';
CREATE USER 'usr_operador_temp'@'localhost' IDENTIFIED BY 'Temp#2026Segura!';
GRANT SELECT ON libreria_Expo_Final_db.uv_operador_consultas_temporal TO 'usr_operador_temp'@'localhost';
REVOKE SELECT ON libreria_Expo_Final_db.uv_operador_consultas_temporal FROM 'usr_operador_temp'@'localhost';

CREATE INDEX IX_ventas_estado ON ventas (estado_venta);
CREATE INDEX IX_productos_stock ON productos (stock_disponible);


-- ==============================================================
-- PRUEBAS DE EJECUCION (Pruebas válidas)
-- ==============================================================

CALL usp_RegistrarEmpleadoNuevo(
    'William', 'Salazar Benites', '98360110',
    'EMP-016', 'EMPLEADO', 1110.00, 1
);

CALL usp_registrar_venta(
    'María Torres Silva', 9, '2026-03-07 15:32:00', 19.80,
    'COMPLETADA', 'EFECTIVO', 12, 3, 6.60
);


-- ============================================================
-- CAPITULO 6: Reportes gerenciales de la libreria
-- ============================================================
DROP PROCEDURE IF EXISTS sp_reporte_dashboard;
DELIMITER $$
CREATE PROCEDURE sp_reporte_dashboard(
    IN p_id_categoria INT,
    IN p_estado_stock VARCHAR(20)
)
BEGIN
    SELECT
        COUNT(*) AS total_productos,
        IFNULL(SUM(p.stock_disponible), 0) AS unidades_stock,
        IFNULL(SUM(p.stock_disponible = 0), 0) AS productos_agotados,
        IFNULL((
            SELECT SUM(dv.subtotal)
            FROM ventas AS v
            JOIN detalle_venta AS dv ON dv.id_venta = v.id_venta
            JOIN productos AS pv ON pv.id_producto = dv.id_producto
            WHERE v.estado_venta = 'COMPLETADA'
              AND (p_id_categoria = 0 OR pv.id_categoria = p_id_categoria)
              AND (p_estado_stock = 'TODOS'
                   OR (p_estado_stock = 'CON_STOCK' AND pv.stock_disponible > 0)
                   OR (p_estado_stock = 'AGOTADOS' AND pv.stock_disponible = 0))
        ), 0) AS ventas_completadas
    FROM productos AS p
    WHERE (p_id_categoria = 0 OR p.id_categoria = p_id_categoria)
      AND (p_estado_stock = 'TODOS'
           OR (p_estado_stock = 'CON_STOCK' AND p.stock_disponible > 0)
           OR (p_estado_stock = 'AGOTADOS' AND p.stock_disponible = 0));

    SELECT c.nombre_categoria AS categoria,
           IFNULL(SUM(CASE WHEN v.id_venta IS NOT NULL THEN dv.subtotal ELSE 0 END), 0) AS total
    FROM categorias AS c
    LEFT JOIN productos AS p ON p.id_categoria = c.id_categoria
      AND (p_estado_stock = 'TODOS'
           OR (p_estado_stock = 'CON_STOCK' AND p.stock_disponible > 0)
           OR (p_estado_stock = 'AGOTADOS' AND p.stock_disponible = 0))
    LEFT JOIN detalle_venta AS dv ON dv.id_producto = p.id_producto
    LEFT JOIN ventas AS v ON v.id_venta = dv.id_venta
      AND v.estado_venta = 'COMPLETADA'
    WHERE (p_id_categoria = 0 OR c.id_categoria = p_id_categoria)
    GROUP BY c.id_categoria, c.nombre_categoria
    ORDER BY total DESC, c.nombre_categoria;

    SELECT DATE_FORMAT(v.fecha_venta, '%Y-%m') AS mes,
           IFNULL(SUM(dv.subtotal), 0) AS total
    FROM ventas AS v
    JOIN detalle_venta AS dv ON dv.id_venta = v.id_venta
    JOIN productos AS p ON p.id_producto = dv.id_producto
    WHERE v.estado_venta = 'COMPLETADA'
      AND v.fecha_venta >= DATE_SUB(CURDATE(), INTERVAL 5 MONTH)
      AND (p_id_categoria = 0 OR p.id_categoria = p_id_categoria)
      AND (p_estado_stock = 'TODOS'
           OR (p_estado_stock = 'CON_STOCK' AND p.stock_disponible > 0)
           OR (p_estado_stock = 'AGOTADOS' AND p.stock_disponible = 0))
    GROUP BY DATE_FORMAT(v.fecha_venta, '%Y-%m')
    ORDER BY mes;
END$$
DELIMITER ;


-- ============================================================
-- USUARIOS DE INICIO DE SESION PARA LA APP (Clave: 123456)
-- ============================================================
INSERT INTO usuarios (id_empleado, username, nombre_completo, rol, es_activo, password_hash) VALUES
(11, 'admin', 'Dalton Fernandez de Cordoba', 'ADMINISTRADOR', 1, '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/HS.iK8i'),
(1, 'empleado', 'Ana Martínez León', 'EMPLEADO', 1, '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/HS.iK8i');

FLUSH PRIVILEGES;