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

-- Actualizado 08 julio 2026

-- Datos de prueba
INSERT INTO marcas (marca) VALUES 
('Lincoln'),
('ESAB'),
('Miller'),
('Harris'),
('Victor'),
('Makita'),
('Bosch'),
('Truper'),
('Dewalt'),
('Delta'),
('Milwaukee'),
('Stanley'),
('Irwin'),
('Bahco'),
('Wiss'),
('Mitutoyo'),
('Starrett'),
('Sharpie'),
('Norton'),
('Wilton'),
('Strong Hand Tools'),
('Ineco'),
('Yale'),
('Crosby'),
('3M Speedglas'),
('3M'),
('Weldas'),
('Kidde'),
('Nederman');

INSERT INTO categorias (categoria, stockminimo) VALUES
('Equipo de soldadura', 3),
('Equipo de corte', 3),
('Herramienta eléctrica', 3),
('Herramienta manual', 3),
('Accesorio de limpieza', 3),
('Accesorio de soldadura', 3),
('Herramienta de medición', 3),
('Herramienta de trazado', 3),
('Accesorio TIG', 3),
('Accesorio de corte', 3),
('Accesorio de desbaste', 3),
('Accesorio de perforación', 3),
('Herramienta de sujeción', 3),
('Equipo de trabajo', 3),
('Herramienta de elevación', 3),
('Equipo de elevación', 3),
('Equipo de izaje', 3),
('Equipo de gas', 3),
('EPP (Protección)', 3),
('Seguridad industrial', 3);


INSERT INTO herramientas (idcategoria, idmarca, tipo, modelo, descripcion, fotografia, esinalambrico, voltaje) VALUES
(1, 1, 'Eléctrica', 'Máquina de soldar inverter SMAW', 'Equipo para soldadura con electrodo revestido (6011, 7018, etc.)', NULL, 'No', 220),
(1, 2, 'Eléctrica', 'Máquina de soldar inverter SMAW', 'Equipo para soldadura con electrodo revestido (6011, 7018, etc.)', NULL, 'No', 220),
(1, 3, 'Eléctrica', 'Soldadora MIG/MAG', 'Máquina que usa alambre continuo y gas para soldar rápido', NULL, 'No', 220),
(1, 2, 'Eléctrica', 'Soldadora MIG/MAG', 'Máquina que usa alambre continuo y gas para soldar rápido', NULL, 'No', 220),
(1, 1, 'Eléctrica', 'Soldadora TIG', 'Soldadura precisa con tungsteno y gas argón', NULL, 'No', 220),
(2, 3, 'Eléctrica', 'Máquina de corte plasma', 'Corta metal con plasma eléctrico de alta temperatura', NULL, 'No', 220),
(2, 4, 'Eléctrica', 'Oxiacetileno (equipo completo)', 'Sistema de corte y calentamiento con oxígeno y acetileno', NULL, 'No', 220),
(2, 5, 'Eléctrica', 'Oxiacetileno (equipo completo)', 'Sistema de corte y calentamiento con oxígeno y acetileno', NULL, 'No', 220),
(3, 6, 'Eléctrica', 'Esmeril angular de 4 1/2"', 'Sirve para cortar, desbastar y pulir metal', NULL, 'No', 220),
(3, 7, 'Eléctrica', 'Esmeril angular de 4 1/2"', 'Sirve para cortar, desbastar y pulir metal', NULL, 'No', 220),
(3, 8, 'Eléctrica', 'Esmeril angular de 7"', 'Sirve para cortar, desbastar y pulir metal un poco mas grandes', NULL, 'No', 220),
(3, 9, 'Eléctrica', 'Esmeril angular de 7"', 'Sirve para cortar, desbastar y pulir metal un poco mas grandes', NULL, 'No', 220),
(3, 7, 'Eléctrica', 'Taladro eléctrico', 'Perfora metales usando brocas', NULL, 'No', 220),
(3, 9, 'Eléctrica', 'Taladro eléctrico', 'Perfora metales usando brocas', NULL, 'No', 220),
(3, 10, 'Eléctrica', 'Taladro de banco', 'Taladro fijo de mayor precisión para perforaciones rectas', NULL, 'No', 220),
(3, 8, 'Eléctrica', 'Taladro de banco', 'Taladro fijo de mayor precisión para perforaciones rectas', NULL, 'No', 220),
(3, 9, 'Eléctrica', 'Sierra sensitiva (tronzadora)', 'Corta perfiles y tubos con disco abrasivo', NULL, 'No', 220),
(3, 11, 'Eléctrica', 'Sierra cinta', 'Corta metal con hoja continua, más limpio que la sensitiva', NULL, 'No', 220),
(4, 12, 'Manual', 'Martillo picador de escoria', 'Remueve escoria de soldadura SMAW', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Martillo picador de escoria', 'Remueve escoria de soldadura SMAW', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Cepillo de alambre manual', 'Limpia cordones y elimina óxido o residuos', NULL, 'Sí', 0),
(5, 7, 'Manual', 'Cepillo de alambre para esmeril', 'Se usa en esmeril para limpieza rápida de metal', NULL, 'Sí', 0),
(4, 13, 'Manual', 'Alicate de presión (tipo perro)', 'Sujeta piezas firmemente para soldar', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Prensa tipo C', 'Mantiene piezas alineadas durante armado y soldadura', NULL, 'Sí', 0),
(4, 12, 'Manual', 'Prensa rápida', 'Sujeción rápida para piezas pequeñas o medianas', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Tenaza', 'Sirve para agarrar piezas calientes o sujetar metal', NULL, 'Sí', 0),
(6, 1, 'Eléctrica', 'Pinza porta electrodo', 'Sujeta el electrodo y conduce corriente al material', NULL, 'No', 220),
(6, 2, 'Eléctrica', 'Pinza de masa (tierra)', 'Conecta el retorno de corriente a la pieza', NULL, 'No', 220),
(6, 1, 'Eléctrica', 'Cables de soldadura', 'Transportan corriente desde la máquina hasta la pieza', NULL, 'No', 220),
(4, 12, 'Manual', 'Martillo de bola', 'Se usa para golpes de ajuste y armado', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Combo (martillo de carpintero)', 'Útil para armado, aunque menos común en soldadura pesada', NULL, 'Sí', 0),
(4, 14, 'Manual', 'Lima plana', 'Desbasta y alisa bordes de metal', NULL, 'Sí', 0),
(4, 14, 'Manual', 'Lima redonda', 'Ajusta orificios y redondea bordes', NULL, 'Sí', 0),
(4, 12, 'Manual', 'Cortafrío (cincel)', 'Corta metal con golpes de martillo', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Punzón', 'Marca puntos para perforar con broca', NULL, 'Sí', 0),
(4, 12, 'Manual', 'Juego de llaves combinadas', 'Ajuste de tuercas y pernos en equipos', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Juego de llaves combinadas', 'Ajuste de tuercas y pernos en equipos', NULL, 'Sí', 0),
(4, 14, 'Manual', 'Llave inglesa', 'Ajustable para diferentes tamaños de tuercas', NULL, 'Sí', 0),
(4, 12, 'Manual', 'Dados y ratchet', 'Ajuste rápido de pernos en montaje', NULL, 'Sí', 0),
(4, 12, 'Manual', 'Destornilladores', 'Ajuste de tornillos y mantenimiento de equipos', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Alicate universal', 'Corta y sujeta alambres o piezas pequeñas', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Alicate de corte diagonal', 'Corta alambre, cable y bridas', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Alicate punta larga', 'Manipula piezas pequeñas o en espacios estrechos', NULL, 'Sí', 0),
(4, 8, 'Manual', 'Cizalla manual', 'Corta láminas delgadas de metal', NULL, 'Sí', 0),
(4, 15, 'Manual', 'Tijera para metal', 'Corte de planchas delgadas y ductos', NULL, 'Sí', 0),
(7, 12, 'Manual', 'Flexómetro (cinta métrica)', 'Mide longitudes y dimensiones de piezas', NULL, 'Sí', 0),
(7, 16, 'Manual', 'Regla metálica', 'Medición directa en superficies planas', NULL, 'Sí', 0),
(7, 8, 'Manual', 'Escuadra metálica', 'Verifica ángulos de 90°', NULL, 'Sí', 0),
(7, 17, 'Manual', 'Escuadra combinada', 'Permite medir 90°, 45° y marcar líneas', NULL, 'Sí', 0),
(7, 16, 'Manual', 'Calibrador Vernier (pie de rey)', 'Mide diámetros, espesores y profundidades', NULL, 'Sí', 0),
(7, 16, 'Manual', 'Micrómetro', 'Medición precisa de espesores', NULL, 'Sí', 0),
(7, 12, 'Manual', 'Nivel de burbuja', 'Verifica alineación horizontal y vertical', NULL, 'Sí', 0),
(8, 17, 'Manual', 'Compás de puntas', 'Marca circunferencias y distancias en metal', NULL, 'Sí', 0),
(8, 16, 'Eléctrica', 'Gramil (trazador de altura)', 'Traza líneas a cierta altura en superficies metálicas', NULL, 'No', 220),
(8, 8, 'Manual', 'Punta de trazar', 'Marca líneas sobre metal antes del corte', NULL, 'Sí', 0),
(8, 18, 'Manual', 'Marcador permanente industrial', 'Marca líneas temporales en metal', NULL, 'Sí', 0),
(8, 8, 'Manual', 'Tiza industrial', 'Marcado rápido sobre superficies oscuras', NULL, 'Sí', 0),
(9, 19, 'Manual', 'Piedra para afilar tungsteno', 'Afilado de tungsteno para soldadura TIG', NULL, 'Sí', 0),
(10, 7, 'Manual', 'Disco de corte', 'Disco abrasivo para cortar metal con esmeril', NULL, 'Sí', 0),
(11, 19, 'Manual', 'Disco flap (lija)', 'Lija metálica para pulido y acabado', NULL, 'Sí', 0),
(11, 9, 'Manual', 'Disco de desbaste', 'Desbasta soldaduras y elimina material sobrante', NULL, 'Sí', 0),
(12, 7, 'Manual', 'Brocas para metal', 'Se usan con taladro para perforar acero', NULL, 'Sí', 0),
(4, 13, 'Manual', 'Juego de machos y terrajas', 'Realiza roscas internas y externas', NULL, 'Sí', 0),
(13, 20, 'Manual', 'Tornillo de banco (morsa)', 'Sujeta piezas para corte, desbaste o armado', NULL, 'No', 0),
(14, 21, 'Manual', 'Mesa de soldadura', 'Mesa metálica para armado y fijación de piezas', NULL, 'No', 0),
(15, 8, 'Manual', 'Gatos hidráulicos', 'Levanta estructuras o piezas pesadas', NULL, 'Sí', 0),
(15, 22, 'Manual', 'Gatos hidráulicos', 'Levanta estructuras o piezas pesadas', NULL, 'Sí', 0),
(16, 23, 'Eléctrica', 'Polipasto (tecle)', 'Levanta piezas pesadas con cadena o cable', NULL, 'No', 220),
(17, 24, 'Manual', 'Eslingas', 'Levanta estructuras con grúa o tecle', NULL, 'Sí', 0),
(17, 24, 'Manual', 'Grilletes', 'Conecta eslingas y cadenas con seguridad', NULL, 'Sí', 0),
(2, 4, 'Eléctrica', 'Soplete oxiacetilénico', 'Herramienta para cortar o calentar metal con gas', NULL, 'No', 220),
(18, 5, 'Manual', 'Reguladores de oxígeno', 'Controla presión de oxígeno en oxicorte', NULL, 'Sí', 0),
(18, 5, 'Manual', 'Reguladores de acetileno', 'Controla presión del acetileno para corte o calentamiento', NULL, 'Sí', 0),
(18, 4, 'Manual', 'Mangueras para gas', 'Transporta oxígeno y acetileno hacia el soplete', NULL, 'Sí', 0),
(18, 5, 'Manual', 'Boquillas de corte', 'Controlan el tipo de llama y potencia de corte', NULL, 'Sí', 0),
(19, 25, 'Manual', 'Careta de soldar automática', 'Protege rostro y ojos contra radiación del arco', NULL, 'Sí', 0),
(19, 26, 'Manual', 'Lentes de seguridad', 'Protegen ojos contra chispas y partículas', NULL, 'Sí', 0),
(19, 1, 'Manual', 'Guantes de cuero para soldar', 'Protegen manos contra calor y salpicaduras', NULL, 'Sí', 0),
(19, 27, 'Manual', 'Mandil o chaqueta de cuero', 'Protege el cuerpo contra chispas y calor', NULL, 'Sí', 0),
(19, 8, 'Manual', 'Polainas', 'Protege piernas y botas de escoria caliente', NULL, 'Sí', 0),
(19, 26, 'Manual', 'Respirador para humos metálicos', 'Reduce inhalación de humos de soldadura', NULL, 'Sí', 0),
(19, 26, 'Manual', 'Orejeras o tapones auditivos', 'Protege contra ruido de esmerilado y corte', NULL, 'Sí', 0),
(20, 28, 'Manual', 'Extintor', 'Control de incendios por chispas o gas', NULL, 'Sí', 0),
(20, 29, 'Manual', 'Extractor de humos', 'Extrae humo y gases generados al soldar', NULL, 'Sí', 0);

INSERT INTO personas (apellidos, nombres, tipodoc, nrodoc, telefono, direccion) VALUES 
('DE LA CRUZ MESIAS', 'ELIAN LUCIA', 'DNI', '77138134', '956000111', NULL),
('ARONI OBREGON', 'ISAIAS', 'DNI', '71839981', '956000112', NULL),
('VILLAMARES MESIAS', 'ENRIQUE ARTURO', 'DNI', '21875430', '956000113', NULL),
('RUIZ OLIVERA', 'ALEXANDER', 'DNI', '76343087', '956000114', NULL),
('MAGALLANES CRISOSTOMO', 'MANUEL ALONSO', 'DNI', '73342055', '956000115', NULL),
('VILLALOBOS VALECILLOS', 'BORIS ANTONIO', 'CEX', '6105068', '956000116', NULL),
('DE LA CRUZ MESIAS', 'EILEN CRISTINA', 'DNI', '48398325', '956000117', NULL),
('CAMPOS DAVILA', 'JUAN CARLOS', 'DNI', '47460202', '956000118', NULL),
('DE LA CRUZ MESIAS', 'KARLA DEL ROSARIO', 'DNI', '77138133', '956000119', NULL),
('PAREDES GIL', 'LUIS FERNANDO', 'DNI', '75702312', '956000120', NULL),
('AGURTO HIDALGO', 'MARTIN JHONNY', 'DNI', '80235781', '956000121', NULL),
('DE LA CRUZ CRISOSTOMO', 'PABLO CESAR', 'DNI', '21861449', '956000122', NULL),
('ALFARO FELIX', 'YONAL ERICK', 'DNI', '47670585', '956000123', NULL),
('JOAQUIN RICARDO', 'QUISPE VELASQUEZ', 'DNI', '72500433', '956000124', NULL),
('SAAVEDRA OLIVERA', 'JEYSON YOYMER', 'DNI', '60052724', '956000125', NULL);

-- Pablo César (ID 12)
INSERT INTO usuarios (idpersona, nombreusuario, claveacceso) VALUES
	(12, 'pablo', 'POR_ENCRIPTAR');

INSERT INTO areas (nombrearea) VALUES
('PREVENCIONISTA'),
('SOLDADOR'),
('ARMADOR'),
('OFICIAL AYUDANTE'),
('SUPERVISORA'),
('SECRETARIA'),
('CALDELERO'),
('SUPERVISOR');

INSERT INTO proveedores (ruc, razonsocial, nombrecomercial, direccion, telefono, contacto) VALUES
('20610949411', 'ECOTEC SOLDADURAS Y ABRASIVOS S.A.C.', 'ECOTEC', NULL, '956111001', 'Hugo Sandoval Munayco'),
('20556340171', 'ACEROS Y PERFILES RC SAC', 'PERFILES RC', NULL, '956111002', 'Carlos Antón Peña'),
('20102120494', 'FERMET SRL', 'FERMET', NULL, '956111003', 'Fiorela Apolaya Cárdenas'),
('20611404167', 'GRUPO SAFETY DE LA CRUZ S.A.C.', 'GRUPO SAFETY', NULL, '956111004', 'Cristina Mendoza Manrique');

SELECT * FROM personas;
SELECT * FROM personas WHERE nrodoc = '73342055';