-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1:3306
-- Tiempo de generación: 23-10-2025 a las 16:16:50
-- Versión del servidor: 8.3.0
-- Versión de PHP: 8.2.18

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `sighi`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacenes`
--

DROP TABLE IF EXISTS `almacenes`;
CREATE TABLE IF NOT EXISTS `almacenes` (
  `idalmacen` int NOT NULL AUTO_INCREMENT,
  `iddependencias` int NOT NULL,
  `idResponsableEmpleado` int NOT NULL,
  `nombre` varchar(45) NOT NULL COMMENT 'Ej: Almacén Central, Depósito Planta Baja',
  `ubicacion_detallada` varchar(100) DEFAULT NULL COMMENT 'Ubicación específica dentro de la dependencia',
  PRIMARY KEY (`idalmacen`),
  KEY `fk_almacenes_empleados1_idx` (`idResponsableEmpleado`),
  KEY `fk_almacenes_dependencias1_idx` (`iddependencias`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `areascobertura`
--

DROP TABLE IF EXISTS `areascobertura`;
CREATE TABLE IF NOT EXISTS `areascobertura` (
  `idarea` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(45) NOT NULL,
  `ubicaciones` json DEFAULT NULL,
  PRIMARY KEY (`idarea`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `areascobertura`
--

INSERT INTO `areascobertura` (`idarea`, `nombre`, `ubicaciones`) VALUES
(1, 'zona 2', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `asignaciontecnicos`
--

DROP TABLE IF EXISTS `asignaciontecnicos`;
CREATE TABLE IF NOT EXISTS `asignaciontecnicos` (
  `idasignacion` int NOT NULL AUTO_INCREMENT,
  `idtecnicos` int NOT NULL,
  `idsolicitud` int NOT NULL,
  `fecha_inicio` datetime DEFAULT NULL COMMENT 'Cuando el técnico comienza el trabajo',
  `fecha_fin` datetime DEFAULT NULL COMMENT 'Cuando completa el trabajo',
  `observaciones` varchar(300) DEFAULT NULL,
  `es_principal` tinyint(1) DEFAULT '0',
  `fecha_asignacion` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`idasignacion`),
  KEY `fk_asignacionTecnicos_tecnicos1_idx` (`idtecnicos`),
  KEY `fk_asignacionTecnicos_solicitud1_idx` (`idsolicitud`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categoria`
--

DROP TABLE IF EXISTS `categoria`;
CREATE TABLE IF NOT EXISTS `categoria` (
  `idcategoria` int NOT NULL,
  `nombre` varchar(45) DEFAULT NULL,
  `tipo` tinyint(1) DEFAULT '0' COMMENT 'Tipo 0 son categoria para equipos y 1 para repuestos',
  PRIMARY KEY (`idcategoria`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cordinadores`
--

DROP TABLE IF EXISTS `cordinadores`;
CREATE TABLE IF NOT EXISTS `cordinadores` (
  `id` int NOT NULL AUTO_INCREMENT,
  `idempleados` int NOT NULL,
  `idarea` int NOT NULL,
  `fecha` date DEFAULT NULL,
  `detalle` varchar(45) DEFAULT NULL COMMENT 'para alguna aclaracion',
  PRIMARY KEY (`id`),
  KEY `fk_cordinadores_empleados1_idx` (`idempleados`),
  KEY `fk_cordinadores_areasCobertura1_idx` (`idarea`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `credenciales`
--

DROP TABLE IF EXISTS `credenciales`;
CREATE TABLE IF NOT EXISTS `credenciales` (
  `usuarios_idusuarios` int NOT NULL,
  `password_hash` varchar(200) NOT NULL,
  `fecha_ultimo_cambio_password` datetime DEFAULT NULL,
  KEY `fk_credenciales_usuarios1_idx` (`usuarios_idusuarios`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `dependencias`
--

DROP TABLE IF EXISTS `dependencias`;
CREATE TABLE IF NOT EXISTS `dependencias` (
  `iddependencias` int NOT NULL AUTO_INCREMENT,
  `areasCobertura_idarea` int NOT NULL,
  `nombre` varchar(60) DEFAULT NULL,
  `direccion` varchar(60) DEFAULT NULL,
  `ubicacion` json DEFAULT NULL COMMENT 'latitul y longitud',
  PRIMARY KEY (`iddependencias`),
  KEY `fk_dependencias_areasCobertura1_idx` (`areasCobertura_idarea`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `dependencias`
--

INSERT INTO `dependencias` (`iddependencias`, `areasCobertura_idarea`, `nombre`, `direccion`, `ubicacion`) VALUES
(1, 1, 'hospital central', 'juni 123', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `empleados`
--

DROP TABLE IF EXISTS `empleados`;
CREATE TABLE IF NOT EXISTS `empleados` (
  `idempleados` int NOT NULL AUTO_INCREMENT COMMENT 'La tabla  contiene la información de todo el personal, independientemente de si tienen o no acceso al sistema (usuario activo).',
  `jefe_empleados` int DEFAULT NULL COMMENT 'indica quien es jefe  dequien para el organigrama',
  `dependencias_iddependencias` int DEFAULT NULL,
  `nombre` varchar(45) NOT NULL,
  `apellido` varchar(45) NOT NULL,
  `cargo` varchar(45) DEFAULT NULL COMMENT 'El puesto físico u operativo (no es el rol de seguridad).',
  `email` varchar(100) NOT NULL,
  `celular` varchar(20) DEFAULT NULL,
  `tipoEmpleado` enum('MANTENIMINETO','TECNICO','ADMINISTRATIVO') DEFAULT NULL COMMENT ' VEr  importante para hacer busquedas rapidas en la tabla ENUM(''MANTENIMINETO'', ''TECNICO'', ''ADMINISTRATIVO'')',
  PRIMARY KEY (`idempleados`),
  KEY `fk_empleados_empleados1_idx` (`jefe_empleados`),
  KEY `fk_empleados_dependencias1_idx` (`dependencias_iddependencias`)
) ENGINE=InnoDB AUTO_INCREMENT=112 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `empleados`
--

INSERT INTO `empleados` (`idempleados`, `jefe_empleados`, `dependencias_iddependencias`, `nombre`, `apellido`, `cargo`, `email`, `celular`, `tipoEmpleado`) VALUES
(101, 101, NULL, 'Ana', 'López', 'Directora de Mantenimiento', 'ana.lopez@hospitales.com', '987654321', 'ADMINISTRATIVO'),
(102, 101, NULL, 'Carlos', 'Ruiz', 'Coordinador Área Norte', 'carlos.ruiz@hospitales.com', '987654322', 'ADMINISTRATIVO'),
(103, 102, NULL, 'Elena', 'Pérez', 'Jefa de Hospital', 'elena.perez@hospitales.com', '987654323', 'ADMINISTRATIVO'),
(104, 102, NULL, 'Fernando', 'Díaz', 'Técnico Electricista', 'fernando.diaz@hospitales.com', '987654324', 'TECNICO'),
(105, 103, NULL, 'Rosa', 'Gómez', 'Administrativa', 'rosa.gomez@hospitales.com', '987654325', 'ADMINISTRATIVO'),
(106, 103, NULL, 'Héctor', 'Vera', 'Conserje', 'hector.vera@hospitales.com', '987654326', ''),
(111, NULL, 1, 'martin', 'piriz', 'admin', 'mpirizdutra@gmail.com', '2664859913', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `equipos`
--

DROP TABLE IF EXISTS `equipos`;
CREATE TABLE IF NOT EXISTS `equipos` (
  `idequipos` int NOT NULL,
  `idCategoria` int NOT NULL,
  `iddependencias` int NOT NULL,
  `marca` varchar(45) NOT NULL,
  `modelo` varchar(45) DEFAULT NULL,
  `condicion` varchar(45) DEFAULT NULL,
  `foto` varchar(120) DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  PRIMARY KEY (`idequipos`),
  KEY `fk_equipos_dependencias1_idx` (`iddependencias`),
  KEY `fk_equipos_categoria1_idx` (`idCategoria`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `historialestados`
--

DROP TABLE IF EXISTS `historialestados`;
CREATE TABLE IF NOT EXISTS `historialestados` (
  `idhistorialEstados` int NOT NULL AUTO_INCREMENT,
  `idsolicitud` int NOT NULL,
  `estado` varchar(45) DEFAULT NULL,
  `detalle` varchar(45) DEFAULT NULL,
  `fecha` datetime DEFAULT NULL,
  PRIMARY KEY (`idhistorialEstados`),
  KEY `fk_historialEstados_solicitud1_idx` (`idsolicitud`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `inventariorepuestos`
--

DROP TABLE IF EXISTS `inventariorepuestos`;
CREATE TABLE IF NOT EXISTS `inventariorepuestos` (
  `idinventario` int NOT NULL AUTO_INCREMENT COMMENT 'Stock de repuestos por almacen',
  `idalmacen` int NOT NULL,
  `idrepuestos` int NOT NULL,
  `cantidad` int NOT NULL DEFAULT '0',
  `ubicacion_estante` varchar(45) DEFAULT NULL,
  `ultima_actualizacion` datetime NOT NULL,
  PRIMARY KEY (`idinventario`),
  KEY `fk_inventarioRepuestos_almacenes1_idx` (`idalmacen`),
  KEY `fk_inventarioRepuestos_repuestos1_idx` (`idrepuestos`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `jefehospital`
--

DROP TABLE IF EXISTS `jefehospital`;
CREATE TABLE IF NOT EXISTS `jefehospital` (
  `id` int NOT NULL,
  `idempleados` int NOT NULL,
  `iddependencias` int NOT NULL,
  `fecha` date NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_jefeHospital_dependencias1_idx` (`iddependencias`),
  KEY `fk_jefeHospital_empleados1_idx` (`idempleados`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `modulos`
--

DROP TABLE IF EXISTS `modulos`;
CREATE TABLE IF NOT EXISTS `modulos` (
  `idmodulos` varchar(25) NOT NULL,
  `nombre` varchar(50) DEFAULT NULL,
  `ruta` varchar(100) DEFAULT NULL COMMENT 'Nombre del módulo para el menú.',
  PRIMARY KEY (`idmodulos`),
  UNIQUE KEY `idmodulos_UNIQUE` (`idmodulos`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `modulos`
--

INSERT INTO `modulos` (`idmodulos`, `nombre`, `ruta`) VALUES
('coord_panel', 'Panel del Coordinador', '/coordinator_panel'),
('gest_dependencias', 'Gestor de Dependencias', '/dependencias'),
('inventario', 'Inventario de Repuestos', '/inventory'),
('mapa_hosp', 'Mapa de Hospitales', '/map'),
('organigrama', 'Organigrama', '/organigrama'),
('reportes', 'Reportes Estadísticos', '/reports'),
('solicitante_panel', 'Panel del Solicitante', '/solicitante_panel'),
('tecnico_panel', 'Panel del Técnico', '/tecnico_panel');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimientosrepuestos`
--

DROP TABLE IF EXISTS `movimientosrepuestos`;
CREATE TABLE IF NOT EXISTS `movimientosrepuestos` (
  `idmovimientos` int NOT NULL AUTO_INCREMENT,
  `idalmacen` int NOT NULL,
  `idrepuestos` int NOT NULL,
  `idsolicitud` int DEFAULT NULL COMMENT 'Si la salida es por una solicitud específica',
  `idempleados` int NOT NULL COMMENT 'Quien realizó el movimiento',
  `tipo_movimiento` enum('ENTRADA','SALIDA','AJUSTE','TRANSFERENCIA') DEFAULT NULL,
  `cantidad` int DEFAULT NULL COMMENT 'Positivo para entradas, negativo para salidas',
  `fecha` datetime DEFAULT CURRENT_TIMESTAMP,
  `documento_referencia` varchar(45) DEFAULT NULL COMMENT 'Número de remito, factura, etc',
  PRIMARY KEY (`idmovimientos`),
  KEY `fk_movimientosRepuestos_repuestos1_idx` (`idrepuestos`),
  KEY `fk_movimientosRepuestos_almacenes1_idx` (`idalmacen`),
  KEY `fk_movimientosRepuestos_empleados1_idx` (`idempleados`),
  KEY `fk_movimientosRepuestos_solicitud1_idx` (`idsolicitud`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `repuestos`
--

DROP TABLE IF EXISTS `repuestos`;
CREATE TABLE IF NOT EXISTS `repuestos` (
  `idrepuestos` int NOT NULL,
  `idcategoria` int NOT NULL,
  `codigo` varchar(45) DEFAULT NULL COMMENT 'Código interno o del fabricante, falta por ver si lo hace el sistema o usamos otra cosa',
  `nombre` varchar(45) NOT NULL,
  `descripcion` varchar(100) DEFAULT NULL,
  `unidad_medida` varchar(20) DEFAULT NULL COMMENT ' ''Ej: UNIDAD, METRO, LITRO, CAJA'',',
  `stock_minimo` int DEFAULT '0' COMMENT 'ejmplo si es 3 y el estock marca 3 da una alerta',
  `precio_referencia` double DEFAULT NULL,
  `compatible_equipos` json DEFAULT NULL COMMENT '''IDs de equipos compatibles: [1, 5, 23]',
  `foto` varchar(120) DEFAULT NULL,
  `activo` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`idrepuestos`),
  KEY `fk_repuestos_categoria1_idx` (`idcategoria`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `roles`
--

DROP TABLE IF EXISTS `roles`;
CREATE TABLE IF NOT EXISTS `roles` (
  `idroles` varchar(50) NOT NULL COMMENT 'jefe_mto -',
  `nombre` varchar(45) DEFAULT NULL COMMENT 'jefe de mantenimineto\n',
  `permiso` json NOT NULL COMMENT 'donde panele_tecnico es la clave primaria de modulo\n\nPermisos JSON: {PANEL_TECNICOS: "READ/WRITE/DENY"} PUEDE QUE TENGAS VARIOS PERMISO O SOLO LEER\n\n{\n  "organigrama": "DENY",\n  "dependencias": "READ/WRITE",\n  "equipamiento": "READ",\n  "procedimientos": "DENY",\n  "inventario": "WRITE",       \n  "estadistica": "DENY"\n}',
  PRIMARY KEY (`idroles`),
  UNIQUE KEY `idroles_UNIQUE` (`idroles`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `roles`
--

INSERT INTO `roles` (`idroles`, `nombre`, `permiso`) VALUES
('admin_full', 'Administrador de Sistema', '{\"reportes\": \"WRITE\", \"mapa_hosp\": \"WRITE\", \"inventario\": \"WRITE\", \"coord_panel\": \"WRITE\", \"organigrama\": \"WRITE\", \"tecnico_panel\": \"WRITE\", \"gest_dependencias\": \"WRITE\", \"solicitante_panel\": \"READ\"}'),
('coordinador', 'Coordinador Regional', '{\"reportes\": \"READ\", \"mapa_hosp\": \"READ\", \"inventario\": \"READ\", \"coord_panel\": \"WRITE\", \"organigrama\": \"READ\", \"tecnico_panel\": \"READ\", \"gest_dependencias\": \"READ\", \"solicitante_panel\": \"READ\"}'),
('jefe_hosp', 'Jefe de Hospital / Solicitante', '{\"reportes\": \"READ\", \"mapa_hosp\": \"READ\", \"inventario\": \"READ\", \"coord_panel\": \"DENY\", \"organigrama\": \"READ\", \"tecnico_panel\": \"DENY\", \"gest_dependencias\": \"READ\", \"solicitante_panel\": \"WRITE\"}'),
('tecnico_mto', 'Técnico de Campo', '{\"reportes\": \"DENY\", \"mapa_hosp\": \"READ\", \"inventario\": \"READ\", \"coord_panel\": \"DENY\", \"organigrama\": \"DENY\", \"tecnico_panel\": \"WRITE\", \"gest_dependencias\": \"READ\", \"solicitante_panel\": \"DENY\"}');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `solicitud`
--

DROP TABLE IF EXISTS `solicitud`;
CREATE TABLE IF NOT EXISTS `solicitud` (
  `idsolicitud` int NOT NULL AUTO_INCREMENT,
  `jefeHospital_id` int NOT NULL,
  `cordinadores_id` int DEFAULT NULL,
  `idequipos` int DEFAULT NULL COMMENT 'cuando es null, en el detalle se puede poner algo como  Instalaciones Fijas del Edificio.',
  `tipo_servicio` enum('electrididad','carpinteria','Hidrosanitaria','Estructura','OTROS') DEFAULT NULL COMMENT 'Fuerza al usuario a categorizar (Ej: ''Equipo'', ''Electricidad'', ''Plomería'', ''Carpintería''). Clave para el enrutamiento.',
  `ubicacionExacta` varchar(45) DEFAULT NULL COMMENT 'Cuando no hay ID de equipo, esta columna se vuelve esencial (Ej: ''Piso 2 - Baño de Hombres'', ''Quirófano 5'').',
  `detalle` varchar(300) NOT NULL,
  `fotos` json DEFAULT NULL COMMENT 'album{fot:''ruta''}',
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `niveUrgencia` enum('BAJA','MEDIA','ALTA') DEFAULT NULL,
  `tipo` tinyint(1) DEFAULT '0' COMMENT 'indaca si es para el cordinador o el personal del hospital se ocupa',
  PRIMARY KEY (`idsolicitud`),
  KEY `fk_solicitud_equipos1_idx` (`idequipos`),
  KEY `fk_solicitud_jefeHospital1_idx` (`jefeHospital_id`),
  KEY `fk_solicitud_cordinadores1_idx` (`cordinadores_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tecnicos`
--

DROP TABLE IF EXISTS `tecnicos`;
CREATE TABLE IF NOT EXISTS `tecnicos` (
  `idtecnicos` int NOT NULL AUTO_INCREMENT,
  `empleados_idempleados` int NOT NULL,
  `espesialidad` json DEFAULT NULL COMMENT '''Especialidades del técnico: ["electricidad", "plomeria", "equipos_medicos"]''',
  `nivel` enum('JUNIOR','SEMI_SENIOR','SENIOR','ESPECIALISTA') DEFAULT 'JUNIOR' COMMENT 'falta hablar con leandro',
  `disponible` tinyint(1) DEFAULT '1',
  `fecha_ingreso` date NOT NULL,
  PRIMARY KEY (`idtecnicos`),
  KEY `fk_tecnicos_empleados1_idx` (`empleados_idempleados`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
CREATE TABLE IF NOT EXISTS `usuarios` (
  `idusuarios` int NOT NULL AUTO_INCREMENT,
  `empleados_idempleados` int NOT NULL,
  `roles_idroles` varchar(50) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`idusuarios`),
  KEY `fk_usuarios_empleados_idx` (`empleados_idempleados`),
  KEY `fk_usuarios_roles1_idx` (`roles_idroles`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`idusuarios`, `empleados_idempleados`, `roles_idroles`, `activo`) VALUES
(1, 101, 'admin_full', 1),
(2, 102, 'coordinador', 1),
(3, 103, 'jefe_hosp', 1),
(4, 104, 'tecnico_mto', 1);

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `almacenes`
--
ALTER TABLE `almacenes`
  ADD CONSTRAINT `fk_almacenes_dependencias1` FOREIGN KEY (`iddependencias`) REFERENCES `dependencias` (`iddependencias`),
  ADD CONSTRAINT `fk_almacenes_empleados1` FOREIGN KEY (`idResponsableEmpleado`) REFERENCES `empleados` (`idempleados`);

--
-- Filtros para la tabla `asignaciontecnicos`
--
ALTER TABLE `asignaciontecnicos`
  ADD CONSTRAINT `fk_asignacionTecnicos_solicitud1` FOREIGN KEY (`idsolicitud`) REFERENCES `solicitud` (`idsolicitud`),
  ADD CONSTRAINT `fk_asignacionTecnicos_tecnicos1` FOREIGN KEY (`idtecnicos`) REFERENCES `tecnicos` (`idtecnicos`);

--
-- Filtros para la tabla `cordinadores`
--
ALTER TABLE `cordinadores`
  ADD CONSTRAINT `fk_cordinadores_areasCobertura1` FOREIGN KEY (`idarea`) REFERENCES `areascobertura` (`idarea`),
  ADD CONSTRAINT `fk_cordinadores_empleados1` FOREIGN KEY (`idempleados`) REFERENCES `empleados` (`idempleados`);

--
-- Filtros para la tabla `credenciales`
--
ALTER TABLE `credenciales`
  ADD CONSTRAINT `fk_credenciales_usuarios1` FOREIGN KEY (`usuarios_idusuarios`) REFERENCES `usuarios` (`idusuarios`);

--
-- Filtros para la tabla `dependencias`
--
ALTER TABLE `dependencias`
  ADD CONSTRAINT `fk_dependencias_areasCobertura1` FOREIGN KEY (`areasCobertura_idarea`) REFERENCES `areascobertura` (`idarea`);

--
-- Filtros para la tabla `empleados`
--
ALTER TABLE `empleados`
  ADD CONSTRAINT `fk_empleados_dependencias1` FOREIGN KEY (`dependencias_iddependencias`) REFERENCES `dependencias` (`iddependencias`),
  ADD CONSTRAINT `fk_empleados_empleados1` FOREIGN KEY (`jefe_empleados`) REFERENCES `empleados` (`idempleados`);

--
-- Filtros para la tabla `equipos`
--
ALTER TABLE `equipos`
  ADD CONSTRAINT `fk_equipos_categoria1` FOREIGN KEY (`idCategoria`) REFERENCES `categoria` (`idcategoria`),
  ADD CONSTRAINT `fk_equipos_dependencias1` FOREIGN KEY (`iddependencias`) REFERENCES `dependencias` (`iddependencias`);

--
-- Filtros para la tabla `historialestados`
--
ALTER TABLE `historialestados`
  ADD CONSTRAINT `fk_historialEstados_solicitud1` FOREIGN KEY (`idsolicitud`) REFERENCES `solicitud` (`idsolicitud`);

--
-- Filtros para la tabla `inventariorepuestos`
--
ALTER TABLE `inventariorepuestos`
  ADD CONSTRAINT `fk_inventarioRepuestos_almacenes1` FOREIGN KEY (`idalmacen`) REFERENCES `almacenes` (`idalmacen`),
  ADD CONSTRAINT `fk_inventarioRepuestos_repuestos1` FOREIGN KEY (`idrepuestos`) REFERENCES `repuestos` (`idrepuestos`);

--
-- Filtros para la tabla `jefehospital`
--
ALTER TABLE `jefehospital`
  ADD CONSTRAINT `fk_jefeHospital_dependencias1` FOREIGN KEY (`iddependencias`) REFERENCES `dependencias` (`iddependencias`),
  ADD CONSTRAINT `fk_jefeHospital_empleados1` FOREIGN KEY (`idempleados`) REFERENCES `empleados` (`idempleados`);

--
-- Filtros para la tabla `movimientosrepuestos`
--
ALTER TABLE `movimientosrepuestos`
  ADD CONSTRAINT `fk_movimientosRepuestos_almacenes1` FOREIGN KEY (`idalmacen`) REFERENCES `almacenes` (`idalmacen`),
  ADD CONSTRAINT `fk_movimientosRepuestos_empleados1` FOREIGN KEY (`idempleados`) REFERENCES `empleados` (`idempleados`),
  ADD CONSTRAINT `fk_movimientosRepuestos_repuestos1` FOREIGN KEY (`idrepuestos`) REFERENCES `repuestos` (`idrepuestos`),
  ADD CONSTRAINT `fk_movimientosRepuestos_solicitud1` FOREIGN KEY (`idsolicitud`) REFERENCES `solicitud` (`idsolicitud`);

--
-- Filtros para la tabla `repuestos`
--
ALTER TABLE `repuestos`
  ADD CONSTRAINT `fk_repuestos_categoria1` FOREIGN KEY (`idcategoria`) REFERENCES `categoria` (`idcategoria`);

--
-- Filtros para la tabla `solicitud`
--
ALTER TABLE `solicitud`
  ADD CONSTRAINT `fk_solicitud_cordinadores1` FOREIGN KEY (`cordinadores_id`) REFERENCES `cordinadores` (`id`),
  ADD CONSTRAINT `fk_solicitud_equipos1` FOREIGN KEY (`idequipos`) REFERENCES `equipos` (`idequipos`),
  ADD CONSTRAINT `fk_solicitud_jefeHospital1` FOREIGN KEY (`jefeHospital_id`) REFERENCES `jefehospital` (`id`);

--
-- Filtros para la tabla `tecnicos`
--
ALTER TABLE `tecnicos`
  ADD CONSTRAINT `fk_tecnicos_empleados1` FOREIGN KEY (`empleados_idempleados`) REFERENCES `empleados` (`idempleados`);

--
-- Filtros para la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD CONSTRAINT `fk_usuarios_empleados` FOREIGN KEY (`empleados_idempleados`) REFERENCES `empleados` (`idempleados`),
  ADD CONSTRAINT `fk_usuarios_roles1` FOREIGN KEY (`roles_idroles`) REFERENCES `roles` (`idroles`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
