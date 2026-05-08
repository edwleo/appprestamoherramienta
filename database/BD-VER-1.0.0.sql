CREATE DATABASE fmicallao;
USE fmicallao;

CREATE TABLE proveedores
(
	idproveedor 	INT AUTO_INCREMENT PRIMARY KEY,
    ruc 			VARCHAR(100) 	NOT NULL,
    razonsocial		VARCHAR(300) 	NOT NULL,
    nombrecomercial	VARCHAR(100) 	NOT NULL,
    direccion		VARCHAR(100) 	NULL,
    telefono		VARCHAR(12) 	NULL,
    contacto 		VARCHAR(100) 	NULL,
    creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT uk_ruc_prv UNIQUE (ruc)
)ENGINE = INNODB;

CREATE TABLE marcas
(
	idmarca 		INT AUTO_INCREMENT PRIMARY KEY,
    marca 			VARCHAR(50) 	NOT NULL,
    creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT uk_marca_mar UNIQUE (marca)
)ENGINE = INNODB;

CREATE TABLE categorias
(
	idcategoria 	INT AUTO_INCREMENT PRIMARY KEY,
    categoria 		VARCHAR(100) 	NOT NULL,
    stockminimo		SMALLINT 		NOT NULL DEFAULT 1,
    creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT uk_categoria_cat UNIQUE (categoria)
)ENGINE = INNODB;

CREATE TABLE areas
(
	idarea 			INT AUTO_INCREMENT PRIMARY KEY,
    nombrearea		VARCHAR(100) 	NOT NULL,
    creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT uk_nombrearea_are UNIQUE (nombrearea)
)ENGINE = INNODB;

/* Esta tabla funciona como una plantilla */
CREATE TABLE herramientas
(
	idherramienta	INT AUTO_INCREMENT PRIMARY KEY,
    idcategoria 	INT 			NOT NULL,
    idmarca 		INT 			NOT NULL,
    tipo 			ENUM('Manual', 'Eléctrica') NOT NULL,
    modelo 			VARCHAR(40) 	NOT NULL,
    descripcion	 	VARCHAR(100) 	NOT NULL, 
    fotografia 		VARCHAR(200) 	NULL,
    esinalambrico 	ENUM('Sí', 'No') NOT NULL,
    voltaje 		DECIMAL(5,2) 	NULL,
	creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT fk_idcategoria_her FOREIGN KEY (idcategoria) REFERENCES categorias (idcategoria),
    CONSTRAINT fk_idmarca_her FOREIGN KEY (idmarca) REFERENCES marcas (idmarca)
)ENGINE = INNODB;

CREATE TABLE personas
(
	idpersona 		INT AUTO_INCREMENT PRIMARY KEY,
    apellidos		VARCHAR(40) 	NOT NULL,
    nombres 		VARCHAR(40)		NOT NULL,
    tipodoc			ENUM('DNI', 'CEX') NOT NULL,
    nrodoc			VARCHAR(12) 	NOT NULL,
    telefono		VARCHAR(12) 	NULL,
    direccion		VARCHAR(100) 	NULL,
	creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT uk_nrodoc_per UNIQUE (tipodoc, nrodoc)
)ENGINE = INNODB;

CREATE TABLE usuarios
(
	idusuario 		INT AUTO_INCREMENT PRIMARY KEY,
    idpersona 		INT 			NOT NULL,
    nombreusuario	VARCHAR(20) 	NOT NULL,
    claveacceso		VARCHAR(70) 	NOT NULL,
    estado 			ENUM('activo', 'inactivo') NOT NULL DEFAULT 'activo',
	creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT uk_idpersona_usu UNIQUE (idpersona),
    CONSTRAINT fk_idpersona_usu FOREIGN KEY (idpersona) REFERENCES personas (idpersona),
    CONSTRAINT uk_nombreusuario_usu UNIQUE (nombreusuario)
)ENGINE = INNODB;


CREATE TABLE compras
(
	idcompra 		INT AUTO_INCREMENT PRIMARY KEY,
    serie 			VARCHAR(5) 		NOT NULL,
    nrocomprobante	SMALLINT 		NOT NULL,
    fechacompra 	DATE 			NOT NULL,
    idproveedor 	INT 			NOT NULL,
    iduserregistro 	INT 			NOT NULL,
	creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT fk_idproveedor_cmp FOREIGN KEY (idproveedor) REFERENCES proveedores (idproveedor),
    CONSTRAINT fk_iduserregistro_cmp FOREIGN KEY (iduserregistro) REFERENCES usuarios (idusuario)
)ENGINE = INNODB;

/* Esto representa la existencia real de herramientas de la empresa */
CREATE TABLE detallecompra
(
	iddetcompra 	INT AUTO_INCREMENT PRIMARY KEY,
    idcompra 		INT 			NOT NULL,
    idherramienta	INT 			NOT NULL,
    cantidad 		SMALLINT 		NOT NULL,
    preciocompra	DECIMAL(7,2) 	NOT NULL,
	numeroserie 	VARCHAR(40) 	NOT NULL,
    codinventario 	VARCHAR(20) 	NULL,
    ubicacion 		VARCHAR(30) 	NULL,
    condicion		ENUM('Libre', 'Ocupado', 'Mantenimiento', 'Baja') NOT NULL,
    CONSTRAINT fk_idcompra_dco FOREIGN KEY (idcompra) REFERENCES compras (idcompra),
    CONSTRAINT uk_idherramienta_dco UNIQUE (idherramienta),
    CONSTRAINT fk_idherramienta_dco FOREIGN KEY (idherramienta) REFERENCES herramientas (idherramienta)
)ENGINE = INNODB;

CREATE TABLE prestamos
(
	idprestamo 		INT AUTO_INCREMENT PRIMARY KEY,
    idsolicita 		INT 			NOT NULL,
    idarea 			INT 			NOT NULL,
    fechasolicitud	DATE 			NOT NULL,
    motivo 			VARCHAR(30) 	NOT NULL,
	creado 			DATETIME 		NOT NULL DEFAULT NOW(),
    modificado 		DATETIME 		NULL,
    CONSTRAINT fk_idsolicita_pre FOREIGN KEY (idsolicita) REFERENCES personas (idpersona),
    CONSTRAINT fk_idarea_pre FOREIGN KEY (idarea) REFERENCES areas (idarea)
)ENGINE = INNODB;

CREATE TABLE detalleprestamo
(
	iddetprestamo	INT AUTO_INCREMENT PRIMARY KEY,
    idprestamo		INT 			NOT NULL,
    idherramienta	INT 			NOT NULL,
    fechaentrega	DATETIME 		NOT NULL COMMENT 'Momento de la asignación',
    fechadevolucion	DATETIME 		NULL COMMENT 'No se puede precisar el momento exacto de retorno',
    conentrega		ENUM('Bueno', 'Regular', 'Malo') NOT NULL,
    condevolucion	ENUM('Bueno', 'Regular', 'Malo') NULL,
    observacion	 	VARCHAR(300) 	NULL,
    fotografia 		VARCHAR(300) 	NULL COMMENT 'Ruta del archivo de imagen',
    iduserentrega	INT 			NOT NULL,
    iduserdevolucion INT 			NULL,
    CONSTRAINT fk_idprestamo_dpr FOREIGN KEY (idprestamo) REFERENCES prestamos (idprestamo),
    CONSTRAINT fk_idherramienta_dpr FOREIGN KEY (idherramienta) REFERENCES herramientas (idherramienta),
    CONSTRAINT fk_iduserentrega_dpr FOREIGN KEY (iduserentrega) REFERENCES usuarios (idusuario),
    CONSTRAINT fk_iduserdevolucion_dpr FOREIGN KEY (iduserdevolucion) REFERENCES usuarios (idusuario)
)ENGINE = INNODB;

-- Datos de prueba
INSERT INTO marcas (marca) VALUES 
	('Bosch'),
    ('Stanley'),
    ('DeWalt');
    
INSERT INTO categorias (categoria, stockminimo) VALUES
	('Taladro', 3),
    ('Amoladora', 3),
    ('Pulidora', 3);

INSERT INTO herramientas (idcategoria, idmarca, tipo, modelo, descripcion, fotografia, esinalambrico, voltaje) VALUES
	(1, 1, 'Eléctrica', 'GSB128', 'Percutor', NULL, 'Sí', 18),
    (2, 2, 'Eléctrica', 'STGS9115', '900W', NULL, 'No', 220);

INSERT INTO personas (apellidos, nombres, tipodoc, nrodoc, telefono, direccion) VALUES 
	('Ochoa Pachas', 'Julio', 'DNI', '74852211', '956111000', 'Calle Alfonso Ugarte 123 - Chincha Alta'),
    ('Prada Jimenez', 'Arturo', 'DNI', '45464477', '956777888', 'Urb. Oliva Razeto Mz. G L1 - Pueblo Nuevo'),
    ('Quintana Perez', 'Raul', 'DNI', '46410022', '956888001', 'Av. Primavera 112 - Pueblo Nuevo'),
    ('Sotelo Peña', 'Gerardo', 'DNI', '74110022', '956333002', 'Jirón Puno 123 - Grocio Prado'),
    ('Castilla Astorayme', 'Miguel', 'CEX', '1452145263', '956333008', 'Av. Argentina 854 - Sunampe');

SELECT * FROM marcas;
SELECT * FROM categorias;
SELECT * FROM herramientas;
SELECT * FROM personas;
SELECT
	h.idherramienta, h.idcategoria, h.idmarca, h.tipo, h.modelo, h.descripcion, h.fotografia, h.esinalambrico, h.voltaje,
    c.categoria, m.marca
	FROM herramientas h
    INNER JOIN categorias c ON c.idcategoria = h.idcategoria
    INNER JOIN marcas m ON m.idmarca = h.idmarca
    WHERE h.idherramienta = 1
    ORDER BY h.idherramienta DESC;