
-- -----------------------------------------------------
-- Schema SIGHI
--
-- SIGHI (Sistema de Gestión de Infraestructura Hospitalaria)
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `SIGHI` DEFAULT CHARACTER SET utf8mb4 ;
USE `SIGHI` ;

-- -----------------------------------------------------
-- Table `SIGHI`.`areasCobertura`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`areasCobertura` (
  `idarea` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(45) NOT NULL,
  `ubicaciones` JSON NULL,
  `coordinador` INT NOT NULL,
  `coordinador_suplente` INT NULL,
  PRIMARY KEY (`idarea`),
  INDEX `fk_areasCobertura_empleados1_idx` (`coordinador` ASC) VISIBLE,
  INDEX `fk_areasCobertura_empleados2_idx` (`coordinador_suplente` ASC) VISIBLE,
  CONSTRAINT `fk_areasCobertura_empleados1`
    FOREIGN KEY (`coordinador`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_areasCobertura_empleados2`
    FOREIGN KEY (`coordinador_suplente`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`dependencias`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`dependencias` (
  `iddependencias` INT NOT NULL AUTO_INCREMENT,
  `hospital_tiene_caps` INT NOT NULL,
  `areasCobertura_idarea` INT NOT NULL,
  `director_jefe` INT NULL,
  `nombre` VARCHAR(60) NULL,
  `direccion` VARCHAR(60) NULL,
  `ubicacion` JSON NULL COMMENT 'latitul y longitud',
  PRIMARY KEY (`iddependencias`),
  INDEX `fk_dependencias_areasCobertura1_idx` (`areasCobertura_idarea` ASC) VISIBLE,
  INDEX `fk_dependencias_dependencias1_idx` (`hospital_tiene_caps` ASC) VISIBLE,
  INDEX `fk_dependencias_empleados1_idx` (`director_jefe` ASC) VISIBLE,
  CONSTRAINT `fk_dependencias_areasCobertura1`
    FOREIGN KEY (`areasCobertura_idarea`)
    REFERENCES `SIGHI`.`areasCobertura` (`idarea`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_dependencias_dependencias1`
    FOREIGN KEY (`hospital_tiene_caps`)
    REFERENCES `SIGHI`.`dependencias` (`iddependencias`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_dependencias_empleados1`
    FOREIGN KEY (`director_jefe`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`empleados`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`empleados` (
  `idempleados` INT NOT NULL AUTO_INCREMENT COMMENT 'La tabla  contiene la información de todo el personal, independientemente de si tienen o no acceso al sistema (usuario activo).',
  `jefe_empleados` INT NOT NULL COMMENT 'indica quien es jefe  dequien para el organigrama',
  `dependencias_iddependencias` INT NULL,
  `cargo` VARCHAR(45) NULL COMMENT 'El puesto físico u operativo (no es el rol de seguridad).',
  `tipoEmpleado` ENUM('Mantenimiento', 'Coordinador', 'Jefe de Hospital', 'Tecnico Infraestructura') NOT NULL DEFAULT 'Mantenimiento' COMMENT 'ENUM(\'Mantenimiento\', \'Coordinador\', \'Jefe de Hospital\', \'Tecnico Infraestructura\')',
  `tipo_origen` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1: Hospital/CAPS, 2: Infraestructura',
  `estado` TINYINT(1) NOT NULL COMMENT '\'0: Inactivo, 1: Activo, 2: Licencia/Vacaciones\'',
  PRIMARY KEY (`idempleados`),
  INDEX `idx_jefe` (`jefe_empleados` ASC) VISIBLE,
  INDEX `fk_empleados_dependencias1_idx` (`dependencias_iddependencias` ASC) VISIBLE,
  INDEX `idx_enrutamiento_smart` (`tipo_origen` ASC, `estado` ASC, `jefe_empleados` ASC) VISIBLE,
  CONSTRAINT `fk_empleados_empleados1`
    FOREIGN KEY (`jefe_empleados`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_empleados_dependencias1`
    FOREIGN KEY (`dependencias_iddependencias`)
    REFERENCES `SIGHI`.`dependencias` (`iddependencias`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`roles`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`roles` (
  `idroles` VARCHAR(50) NOT NULL COMMENT 'jefe_mto -',
  `nombre` VARCHAR(45) NULL COMMENT 'jefe de mantenimineto\n',
  `permiso` JSON NOT NULL COMMENT 'donde panele_tecnico es la clave primaria de modulo\n\nPermisos JSON: {PANEL_TECNICOS: \"READ/WRITE/DENY\"} PUEDE QUE TENGAS VARIOS PERMISO O SOLO LEER\n\n{\n  \"organigrama\": \"DENY\",\n  \"dependencias\": \"READ/WRITE\",\n  \"equipamiento\": \"READ\",\n  \"procedimientos\": \"DENY\",\n  \"inventario\": \"WRITE\",       \n  \"estadistica\": \"DENY\"\n}',
  PRIMARY KEY (`idroles`),
  UNIQUE INDEX `idroles_UNIQUE` (`idroles` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`usuarios`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`usuarios` (
  `idusuarios` INT NOT NULL AUTO_INCREMENT,
  `idempleados` INT NOT NULL,
  `idroles` VARCHAR(50) NOT NULL,
  `activo` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`idusuarios`),
  INDEX `fk_usuarios_empleados_idx` (`idempleados` ASC) VISIBLE,
  INDEX `fk_usuarios_roles1_idx` (`idroles` ASC) VISIBLE,
  CONSTRAINT `fk_usuarios_empleados`
    FOREIGN KEY (`idempleados`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_usuarios_roles1`
    FOREIGN KEY (`idroles`)
    REFERENCES `SIGHI`.`roles` (`idroles`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`credenciales`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`credenciales` (
  `idusuarios` INT NOT NULL,
  `password_hash` VARCHAR(200) NOT NULL,
  `fecha_ultimo_cambio_password` DATETIME NULL,
  INDEX `fk_credenciales_usuarios1_idx` (`idusuarios` ASC) VISIBLE,
  CONSTRAINT `fk_credenciales_usuarios1`
    FOREIGN KEY (`idusuarios`)
    REFERENCES `SIGHI`.`usuarios` (`idusuarios`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`modulos`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`modulos` (
  `idmodulos` VARCHAR(25) NOT NULL,
  `nombre` VARCHAR(50) NULL,
  `ruta` VARCHAR(100) NULL COMMENT 'Nombre del módulo para el menú.',
  PRIMARY KEY (`idmodulos`),
  UNIQUE INDEX `idmodulos_UNIQUE` (`idmodulos` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`categoria`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`categoria` (
  `idcategoria` INT NOT NULL,
  `nombre` VARCHAR(45) NULL,
  `tipo` TINYINT(1) NULL DEFAULT 0 COMMENT 'Tipo 0 son categoria para equipos y 1 para repuestos',
  PRIMARY KEY (`idcategoria`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`equipos`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`equipos` (
  `idequipos` INT NOT NULL,
  `idCategoria` INT NOT NULL,
  `iddependencias` INT NOT NULL,
  `marca` VARCHAR(45) NOT NULL,
  `modelo` VARCHAR(45) NULL,
  `condicion` VARCHAR(45) NULL,
  `foto` VARCHAR(120) NULL,
  `fecha` DATE NULL,
  PRIMARY KEY (`idequipos`),
  INDEX `fk_equipos_dependencias1_idx` (`iddependencias` ASC) VISIBLE,
  INDEX `fk_equipos_categoria1_idx` (`idCategoria` ASC) VISIBLE,
  CONSTRAINT `fk_equipos_dependencias1`
    FOREIGN KEY (`iddependencias`)
    REFERENCES `SIGHI`.`dependencias` (`iddependencias`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_equipos_categoria1`
    FOREIGN KEY (`idCategoria`)
    REFERENCES `SIGHI`.`categoria` (`idcategoria`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`solicitud`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`solicitud` (
  `idsolicitud` INT NOT NULL AUTO_INCREMENT,
  `solicitante` INT NOT NULL,
  `coordinador` INT NOT NULL,
  `tipo_servicio` ENUM('Equipo', 'electrididad', 'carpinteria', 'Hidrosanitaria', 'Estructura') NULL DEFAULT 'Equipo' COMMENT 'Fuerza al usuario a categorizar (Ej: \'Equipo\', \'Electricidad\', \'Plomería\', \'Carpintería\',\'Estructura\'). Clave para el enrutamiento.',
  `idequipos` INT NULL COMMENT 'cuando es null, en el detalle se puede poner algo como  Instalaciones Fijas del Edificio.',
  `ubicacionExacta` VARCHAR(100) NULL COMMENT 'Cuando no hay ID de equipo, esta columna se vuelve esencial (Ej: \'Piso 2 - Baño de Hombres\', \'Quirófano 5\').',
  `titulo` VARCHAR(255) NULL,
  `detalle` VARCHAR(300) NOT NULL,
  `fotos` JSON NULL COMMENT 'album{fot:\'ruta\'}',
  `fecha` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `niveUrgencia` ENUM('BAJA', 'MEDIA', 'ALTA') NULL,
  `estados` ENUM('pendiente', 'asignada', 'en_progreso', 'en_pausa', 'completada', 'rechazada') NULL DEFAULT 0 COMMENT 'ENUM(\'pendiente\', \'asignada\', \'en_progreso\',\'en_pausa\',\'completada\', \'rechazada\')',
  `aprobado` VARCHAR(45) NULL COMMENT 'codigo de aprobacion genrado por la orden de servicio vinculado a la solicitu, si este no es null queda como aprobado el trbajo,\nel jefe de hospital deve pegar ese codigo y eso  habilita la aprobacion',
  PRIMARY KEY (`idsolicitud`),
  INDEX `fk_solicitud_equipos1_idx` (`idequipos` ASC) VISIBLE,
  INDEX `fk_solicitud_empleados1_idx` (`solicitante` ASC) VISIBLE,
  INDEX `fk_solicitud_empleados2_idx` (`coordinador` ASC) VISIBLE,
  CONSTRAINT `fk_solicitud_equipos1`
    FOREIGN KEY (`idequipos`)
    REFERENCES `SIGHI`.`equipos` (`idequipos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_solicitud_empleados1`
    FOREIGN KEY (`solicitante`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_solicitud_empleados2`
    FOREIGN KEY (`coordinador`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`historialEstados`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`historialEstados` (
  `idhistorialEstados` INT NOT NULL AUTO_INCREMENT,
  `idsolicitud` INT NOT NULL,
  `changed_by` INT NOT NULL,
  `estado_anterior` ENUM('creada', 'validada', 'asignada', 'en_progreso', 'en_pausa', 'completada', 'verificada', 'rechazada', 'reprogramacion') NULL COMMENT 'ENUM (\n    \'creada\',      -- Recién subida por el Jefe de Hospital\n    \'validada\',    -- El Coordinador la revisó y aprobó su pertinencia\n    \'asignada\',    -- El Coordinador ya le asignó un Técnico\n    \'en_progreso\', -- El Técnico inició la reparación\n    en_pausa-- Falta de insumos o repuestos (bloqueo)\n    \'completada\',  -- El Técnico finalizó el trabajo\n    \'verificada\',  -- El Jefe o Coordinador dio el visto bueno final\n    \'rechazada\'    -- El Coordinador desestimó el pedido\n)\n\n\nENUM(\'creada\', \'validada\', \'asignada\', \'en_progreso\', \'en_pausa\', \'completada\', \'verificada\', \'rechazada\', \'reprogramacion\')',
  `estado_actual` ENUM('creada', 'validada', 'asignada', 'en_progreso', 'en_pausa', 'completada', 'verificada', 'rechazada', 'reprogramacion') NULL COMMENT 'ENUM (\n  \'creada\',  \'validada\', \'asignada\', \'en_progreso\', \'en_pausa\',\'completada\', \'verificada\', \'rechazada\'\n)\nENUM(\'creada\', \'validada\', \'asignada\', \'en_progreso\',  \'en_pausa\', \'completada\', \'verificada\', \'rechazada\',\'reprogramacion\')\nENUM(\'creada\', \'validada\', \'asignada\', \'en_progreso\', \'en_pausa\', \'completada\', \'verificada\', \'rechazada\', \'reprogramacion\')\nestados de la solisitud mas general:\nENUM(\'pendiente\', \'asignada\', \'en_progreso\',\'en_pausa\',\'completada\', \'rechazada\')',
  `comentario` VARCHAR(45) NULL COMMENT 'nostas de acambios de estado',
  `changed_at` DATETIME NULL,
  PRIMARY KEY (`idhistorialEstados`),
  INDEX `fk_historialEstados_solicitud1_idx` (`idsolicitud` ASC) VISIBLE,
  INDEX `fk_historialEstados_empleados1_idx` (`changed_by` ASC) VISIBLE,
  CONSTRAINT `fk_historialEstados_solicitud1`
    FOREIGN KEY (`idsolicitud`)
    REFERENCES `SIGHI`.`solicitud` (`idsolicitud`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_historialEstados_empleados1`
    FOREIGN KEY (`changed_by`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`perfil_tecnico`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`perfil_tecnico` (
  `empleados_idempleados` INT NOT NULL,
  `espesialidad` JSON NULL COMMENT '\'Especialidades del técnico: [\"electricidad\", \"plomeria\", \"equipos_medicos\"]\'',
  `nivel` ENUM('JUNIOR', 'SEMI_SENIOR', 'SENIOR', 'ESPECIALISTA') NULL DEFAULT 'JUNIOR' COMMENT 'falta hablar con leandro',
  `fecha_ingreso` DATE NOT NULL,
  INDEX `fk_tecnicos_empleados1_idx` (`empleados_idempleados` ASC) VISIBLE,
  CONSTRAINT `fk_tecnicos_empleados1`
    FOREIGN KEY (`empleados_idempleados`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`almacenes`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`almacenes` (
  `idalmacen` INT NOT NULL AUTO_INCREMENT,
  `iddependencias` INT NOT NULL,
  `idResponsableEmpleado` INT NOT NULL,
  `nombre` VARCHAR(45) NOT NULL COMMENT 'Ej: Almacén Central, Depósito Planta Baja',
  `ubicacion_detallada` VARCHAR(100) NULL COMMENT 'Ubicación específica dentro de la dependencia',
  PRIMARY KEY (`idalmacen`),
  INDEX `fk_almacenes_empleados1_idx` (`idResponsableEmpleado` ASC) VISIBLE,
  INDEX `fk_almacenes_dependencias1_idx` (`iddependencias` ASC) VISIBLE,
  CONSTRAINT `fk_almacenes_empleados1`
    FOREIGN KEY (`idResponsableEmpleado`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_almacenes_dependencias1`
    FOREIGN KEY (`iddependencias`)
    REFERENCES `SIGHI`.`dependencias` (`iddependencias`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`repuestos`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`repuestos` (
  `idrepuestos` INT NOT NULL,
  `idcategoria` INT NOT NULL,
  `codigo` VARCHAR(45) NULL COMMENT 'Código interno o del fabricante, falta por ver si lo hace el sistema o usamos otra cosa',
  `nombre` VARCHAR(45) NOT NULL,
  `descripcion` VARCHAR(100) NULL,
  `unidad_medida` VARCHAR(20) NULL COMMENT ' \'Ej: UNIDAD, METRO, LITRO, CAJA\',',
  `stock_minimo` INT NULL DEFAULT 0 COMMENT 'ejmplo si es 3 y el estock marca 3 da una alerta',
  `precio_referencia` DOUBLE NULL,
  `compatible_equipos` JSON NULL COMMENT '\'IDs de equipos compatibles: [1, 5, 23]',
  `foto` VARCHAR(120) NULL,
  `activo` TINYINT(1) NULL DEFAULT 1,
  PRIMARY KEY (`idrepuestos`),
  INDEX `fk_repuestos_categoria1_idx` (`idcategoria` ASC) VISIBLE,
  CONSTRAINT `fk_repuestos_categoria1`
    FOREIGN KEY (`idcategoria`)
    REFERENCES `SIGHI`.`categoria` (`idcategoria`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`inventarioRepuestos`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`inventarioRepuestos` (
  `idinventario` INT NOT NULL AUTO_INCREMENT COMMENT 'Stock de repuestos por almacen',
  `idalmacen` INT NOT NULL,
  `idrepuestos` INT NOT NULL,
  `cantidad` INT NOT NULL DEFAULT 0,
  `ubicacion_estante` VARCHAR(45) NULL,
  `ultima_actualizacion` DATETIME NOT NULL,
  PRIMARY KEY (`idinventario`),
  INDEX `fk_inventarioRepuestos_almacenes1_idx` (`idalmacen` ASC) VISIBLE,
  INDEX `fk_inventarioRepuestos_repuestos1_idx` (`idrepuestos` ASC) VISIBLE,
  CONSTRAINT `fk_inventarioRepuestos_almacenes1`
    FOREIGN KEY (`idalmacen`)
    REFERENCES `SIGHI`.`almacenes` (`idalmacen`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_inventarioRepuestos_repuestos1`
    FOREIGN KEY (`idrepuestos`)
    REFERENCES `SIGHI`.`repuestos` (`idrepuestos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`ordenTrabajo`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`ordenTrabajo` (
  `idordenTrabajo` INT NOT NULL AUTO_INCREMENT,
  `solicitud_idsolicitud` INT NOT NULL,
  `tecnico_asignado` INT NOT NULL,
  `tarea_especifica` JSON NULL COMMENT 'armar una estructura tipo lista de tareas\nCuando el coordinador asigna un tecnico , le asigna la tarea, en caso de q no lla nada en particular que quede vacio pero q depues el cooridnador pueda dar esa tarea\nid sea nr tarea y el detalle, por el momento solo eso\nse arma desde la interfaz',
  `fecha_inicio` DATETIME NULL,
  `obser_iniciales` TINYTEXT NULL,
  `trabajo_realizado` TEXT NULL,
  `repuesto_materiales` JSON NULL COMMENT '{\"items\":[{\"id\":1,\"nombre\":\"prueba\"}]}\n\npodria buscar aca q se uso usar esos datos como busqueda y evitar una relacion inecesario, pero igual va a ver un movimiento del inventario',
  `observaciones_recomendaciones de` TINYTEXT NULL,
  `estado_trabajo` ENUM('pendiente', 'en_progreso', 'fuera_servicio', 'operati', 'requiere_seguimiento', 'falta_repuestos') NULL COMMENT 'ENUM(\'pendiente\', \'en_progreso\', \'completada\', \'en_pausa\')\n\ntengo q definir como desde ionterfaz canmbia el estado del historial, es decir si cambio estado a en_pausa es porque falta algo y deveria\nsaltar el hisotiral_estado diciendo q paso, falta de repuestos y que quede representado en algun lado, depues lo pienso mejor',
  `fecha_fin` DATETIME NULL COMMENT 'cuando finaliza, como es una tabla donde por interfaz esta se va a ir llenando por partes, no puede ser automatica, cuando haga el script para completar la orden\nesta fecha devera ser generada en el servidor.',
  `aprobado` VARCHAR(45) NULL,
  PRIMARY KEY (`idordenTrabajo`),
  INDEX `fk_ordenTrabajo_solicitud1_idx` (`solicitud_idsolicitud` ASC) VISIBLE,
  INDEX `fk_ordenTrabajo_empleados1_idx` (`tecnico_asignado` ASC) VISIBLE,
  CONSTRAINT `fk_ordenTrabajo_solicitud1`
    FOREIGN KEY (`solicitud_idsolicitud`)
    REFERENCES `SIGHI`.`solicitud` (`idsolicitud`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_ordenTrabajo_empleados1`
    FOREIGN KEY (`tecnico_asignado`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`pedidos_materiales`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`pedidos_materiales` (
  `idpedidos` INT NOT NULL AUTO_INCREMENT,
  `ordenTrabajo_idordenTrabajo` INT NOT NULL,
  `repuestos_idrepuestos` INT NOT NULL,
  `empleados_idempleados` INT NOT NULL,
  `cantidad_solicitada` INT NOT NULL DEFAULT 1,
  `estado_pedido` ENUM('solicitado', 'en_compra', 'disponible', 'entregado', 'rechazado') NULL DEFAULT 'solicitado' COMMENT 'ENUM(\'solicitado\', \'en_compra\', \'disponible\', \'entregado\', \'rechazado\')',
  `prioridad` ENUM('normal', 'urgente', 'critico') NULL DEFAULT 'normal',
  `observaciones` TINYTEXT NULL,
  `compras` JSON NULL COMMENT 'alguna inforamcion de compras o documentacion q destactar hay que hablarlo',
  `fecha_solicitud` DATETIME NULL,
  `fecha_recepcion` DATETIME NULL,
  `fecha_entrega` DATETIME NULL,
  `observaciones` VARCHAR(300) NULL,
  PRIMARY KEY (`idpedidos`),
  INDEX `fk_pedidos_materiales_ordenTrabajo1_idx` (`ordenTrabajo_idordenTrabajo` ASC) VISIBLE,
  INDEX `fk_pedidos_materiales_repuestos1_idx` (`repuestos_idrepuestos` ASC) VISIBLE,
  INDEX `fk_pedidos_materiales_empleados1_idx` (`empleados_idempleados` ASC) VISIBLE,
  CONSTRAINT `fk_pedidos_materiales_ordenTrabajo1`
    FOREIGN KEY (`ordenTrabajo_idordenTrabajo`)
    REFERENCES `SIGHI`.`ordenTrabajo` (`idordenTrabajo`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_pedidos_materiales_repuestos1`
    FOREIGN KEY (`repuestos_idrepuestos`)
    REFERENCES `SIGHI`.`repuestos` (`idrepuestos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_pedidos_materiales_empleados1`
    FOREIGN KEY (`empleados_idempleados`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`movimientosRepuestos`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`movimientosRepuestos` (
  `idmovimientos` INT NOT NULL AUTO_INCREMENT,
  `idalmacen` INT NOT NULL COMMENT '\'De qué almacén físico sale o entra\'',
  `idrepuestos` INT NOT NULL COMMENT '\'Qué material se mueve\'',
  `idempleado_opera` INT NOT NULL COMMENT '\'Quién registra el movimiento (Administrativo/tecnico)\'',
  `ordenTrabajo` INT NULL COMMENT '\'Si es SALIDA, a qué OT va. Si es ENTRADA, puede ser NULL\'',
  `idempleado_aprueva` INT NOT NULL COMMENT '\'Vínculo con la solicitud de material que justifica este movimiento\'',
  `pedido_materiales` INT NULL COMMENT '\'Vínculo con la solicitud de material que justifica este movimiento\'',
  `tipo_movimiento` ENUM('ENTRADA', 'SALIDA', 'AJUSTE', 'TRANSFERENCIA', 'CARGA_INICIAL') NULL,
  `cantidad` INT NULL COMMENT 'Positivo para entradas, negativo para salidas',
  `fecha` DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
  `documento_referencia` VARCHAR(45) NULL COMMENT 'Número de remito, factura, etc',
  `comentario` VARCHAR(200) NULL COMMENT 'ej ajuste de imentario por routra de repuesto',
  PRIMARY KEY (`idmovimientos`),
  INDEX `fk_movimientosRepuestos_repuestos1_idx` (`idrepuestos` ASC) VISIBLE,
  INDEX `fk_movimientosRepuestos_almacenes1_idx` (`idalmacen` ASC) VISIBLE,
  INDEX `fk_movimientosRepuestos_empleados1_idx` (`idempleado_opera` ASC) VISIBLE,
  INDEX `fk_movimientosRepuestos_ordenTrabajo1_idx` (`ordenTrabajo` ASC) VISIBLE,
  INDEX `fk_movimientosRepuestos_empleados2_idx` (`idempleado_aprueva` ASC) VISIBLE,
  INDEX `fk_movimientosRepuestos_pedidos_materiales1_idx` (`pedido_materiales` ASC) VISIBLE,
  CONSTRAINT `fk_movimientosRepuestos_repuestos1`
    FOREIGN KEY (`idrepuestos`)
    REFERENCES `SIGHI`.`repuestos` (`idrepuestos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_movimientosRepuestos_almacenes1`
    FOREIGN KEY (`idalmacen`)
    REFERENCES `SIGHI`.`almacenes` (`idalmacen`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_movimientosRepuestos_empleados1`
    FOREIGN KEY (`idempleado_opera`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_movimientosRepuestos_ordenTrabajo1`
    FOREIGN KEY (`ordenTrabajo`)
    REFERENCES `SIGHI`.`ordenTrabajo` (`idordenTrabajo`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_movimientosRepuestos_empleados2`
    FOREIGN KEY (`idempleado_aprueva`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_movimientosRepuestos_pedidos_materiales1`
    FOREIGN KEY (`pedido_materiales`)
    REFERENCES `SIGHI`.`pedidos_materiales` (`idpedidos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`dispositivos`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`dispositivos` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `idusuarios` INT NOT NULL,
  `token_fcm` TEXT NOT NULL,
  `fecha_creacion` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  INDEX `fk_dispositivos_usuarios1_idx` (`idusuarios` ASC) VISIBLE,
  UNIQUE INDEX `token_fcm_UNIQUE` (`token_fcm` ASC) VISIBLE,
  CONSTRAINT `fk_dispositivos_usuarios1`
    FOREIGN KEY (`idusuarios`)
    REFERENCES `SIGHI`.`usuarios` (`idusuarios`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`perfil`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`perfil` (
  `idempleados_perfil` INT NOT NULL,
  `nombre` VARCHAR(45) NOT NULL,
  `apellido` VARCHAR(45) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `cargo` VARCHAR(45) NOT NULL,
  `celular` VARCHAR(30) NOT NULL,
  `foto_perfil` VARCHAR(100) NULL,
  `direccion` VARCHAR(85) NULL,
  PRIMARY KEY (`idempleados_perfil`),
  CONSTRAINT `fk_perfil_empleados1`
    FOREIGN KEY (`idempleados_perfil`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`img`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`img` (
  `idevidenciaVisual` INT NOT NULL,
  `img_url` TEXT NULL,
  `estado` ENUM('antes', 'despues') NULL,
  `fecha` DATETIME NULL,
  `referencia` INT NULL,
  `tipo` ENUM('solicitudes', 'ordenes') NULL,
  `max2` TINYINT NULL DEFAULT 0 COMMENT '1 es q ya estra completo, son dos foto maximo por id solicitu y otras dos por orden',
  PRIMARY KEY (`idevidenciaVisual`),
  INDEX `idx_buscar` (`referencia` ASC, `tipo` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`visitaProgramada`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`visitaProgramada` (
  `idvisitaProgramada` INT NOT NULL AUTO_INCREMENT,
  `solicitud_idsolicitud` INT NOT NULL,
  `tecnico` INT NOT NULL,
  `fecha` DATETIME NULL,
  `titulo` VARCHAR(45) NULL COMMENT 'coordinador cuadno esta viendo la solisitu puede tener un boton para gnerar una posible visita programada, tambien vamos a permitir q el tecnico la cambie o reprograme la visita',
  `tipo_visita` ENUM('reparacion', 'relevamiento', 'preventivo') NULL DEFAULT 'reparacion',
  `changed_by` INT NOT NULL,
  `changed` ENUM('tecnico', 'coordinador') NULL,
  `franja` ENUM('Mañana', 'Tarde', 'Noche', 'Todo el día') NULL DEFAULT 'Mañana' COMMENT 'Ejemplo de Franjas:\n\nMañana: 07:00 a 13:00\n\nTarde: 13:00 a 19:00\n\nNoche/Guardia: 19:00 a 07:00\n\n// ¿Cuántas visitas tiene Martín para mañana a la mañana?\nconst visitas = await db.query(\n    \"SELECT COUNT(*) as total FROM visitaProgramada WHERE idempleado_tecnico = ? AND fecha = ? AND franja = ?\",\n    [idTecnico, \'2026-02-10\', \'Mañana\']\n);\n\nif (visitas[0].total >= 3) {\n    // El sistema avisa, pero como es \"poco estricto\", podrías dejar que el coordinador lo asigne igual.\n    console.log(\"Aviso: El técnico ya tiene mucha carga, pero podés continuar.\");\n}\n\n. Flujo de Trabajo \"Relajado\"\nCoordinador: Crea la OT y dice: \"Santi, pasate por el Hospital mañana a la mañana\". (No pone hora).\n\nTécnico: Ve su lista de \"Mañana\" y él decide el orden (por cercanía o urgencia).\n\nSistema: Cuando el técnico llega y pulsa \"Iniciar Trabajo\" en la App, recién ahí el sistema registra la hora real de inicio.',
  PRIMARY KEY (`idvisitaProgramada`),
  INDEX `fk_visitaProgramada_empleados1_idx` (`changed_by` ASC) VISIBLE,
  INDEX `fk_visitaProgramada_empleados2_idx` (`tecnico` ASC) VISIBLE,
  INDEX `fk_visitaProgramada_solicitud1_idx` (`solicitud_idsolicitud` ASC) VISIBLE,
  CONSTRAINT `fk_visitaProgramada_empleados1`
    FOREIGN KEY (`changed_by`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_visitaProgramada_empleados2`
    FOREIGN KEY (`tecnico`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_visitaProgramada_solicitud1`
    FOREIGN KEY (`solicitud_idsolicitud`)
    REFERENCES `SIGHI`.`solicitud` (`idsolicitud`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`notificaciones`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`notificaciones` (
  `idnotificaciones` INT NOT NULL AUTO_INCREMENT,
  `usuarios_idusuarios` INT NOT NULL,
  `tipo` ENUM('creada', 'validada', 'asignada', 'en_progreso', 'en_pausa', 'completada', 'verificada', 'rechazada', 'reprogramacion', 'alerta_sistema', 'mantenimiento', 'mensaje_general', 'error_proceso', 'pago_notificado') NOT NULL,
  `titulo` TINYTEXT NOT NULL,
  `mensaje` TINYTEXT NULL,
  `leido` TINYINT(1) NOT NULL DEFAULT 0,
  `fecha_create` DATETIME NOT NULL,
  `fecha_read` DATETIME NULL,
  `url_referencia` VARCHAR(100) NULL COMMENT 'ruta de referencia ode busqueda hay que ver como lo hacemos, me refiero a permitir usar get? o usar una funcion q se ejecute  para busca x cosa en caso de q lo amerite\n url deveria estar compuesta por el id y por el modulo, el control de acceo al modulo lo hace el middware, siempre y cuando entremos por rutas post o get\n',
  PRIMARY KEY (`idnotificaciones`),
  INDEX `fk_notificaciones_usuarios1_idx` (`usuarios_idusuarios` ASC) VISIBLE,
  INDEX `idx_usuario_leido` (`usuarios_idusuarios` ASC, `leido` ASC) VISIBLE,
  INDEX `idx_fechas ` (`fecha_create` ASC) VISIBLE,
  CONSTRAINT `fk_notificaciones_usuarios1`
    FOREIGN KEY (`usuarios_idusuarios`)
    REFERENCES `SIGHI`.`usuarios` (`idusuarios`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`aprobaciones`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`aprobaciones` (
  `idaprobaciones` INT NOT NULL COMMENT 'CREATE TABLE IF NOT EXISTS `SIGHI`.`aprobaciones` (\n  `idaprobacion` INT NOT NULL AUTO_INCREMENT,\n  `solicitud_idsolicitud` INT NOT NULL,\n  `ordenTrabajo_idorden` INT NOT NULL,\n  `idempleado_valida` INT NOT NULL COMMENT \'El Jefe de Hospital o Coordinador que da el OK\',\n  `fecha_aprobacion` DATETIME DEFAULT CURRENT_TIMESTAMP,\n  `calificacion` TINYINT(1) NULL COMMENT \'Escala 1-5 para métricas de performance\',\n  `comentario_final` VARCHAR(255) NULL,\n  `firma_digital` TEXT NULL COMMENT \'Base64 de la firma o path del archivo\',\n  PRIMARY KEY (`idaprobacion`),\n  UNIQUE INDEX `idx_unica_aprobacion` (`solicitud_idsolicitud`), -- Una solicitud no se aprueba dos veces\n  CONSTRAINT `fk_aprob_solicitud` FOREIGN KEY (`solicitud_idsolicitud`) REFERENCES `solicitud` (`idsolicitud`),\n  CONSTRAINT `fk_aprob_orden` FOREIGN KEY (`ordenTrabajo_idorden`) REFERENCES `ordenTrabajo` (`idordenTrabajo`),\n  CONSTRAINT `fk_aprob_empleado` FOREIGN KEY (`idempleado_valida`) REFERENCES `empleados` (`idempleados`)\n) ENGINE = InnoDB' /* comment truncated */ /*

CREATE TABLE IF NOT EXISTS `SIGHI`.`laboratorio_firmas` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `solicitud_id` INT NOT NULL,
  `firma_path` VARCHAR(255) NULL COMMENT 'Ruta al archivo PNG',
  `firma_json` LONGTEXT NULL COMMENT 'Coordenadas de los puntos',
  `fecha` DATETIME DEFAULT CURRENT_TIMESTAMP
);*/,
  PRIMARY KEY (`idaprobaciones`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `SIGHI`.`equiposCoordinacion`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `SIGHI`.`equiposCoordinacion` (
  `coordinador` INT NOT NULL,
  `tecnico` INT NOT NULL,
  `fecha_vinculacion` DATETIME NOT NULL,
  `equipos` ENUM('A', 'B', 'C') NULL COMMENT 'todo los 1 son grupo 2 otro gurpo y asi\n\npodria definir una estructura para poder armar \nENUM(\'A\',\'B\',\'C\')',
  PRIMARY KEY (`coordinador`, `tecnico`),
  INDEX `fk_equiposCoordinacion_empleados1_idx` (`coordinador` ASC) VISIBLE,
  INDEX `fk_equiposCoordinacion_empleados2_idx` (`tecnico` ASC) VISIBLE,
  CONSTRAINT `fk_equiposCoordinacion_empleados1`
    FOREIGN KEY (`coordinador`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_equiposCoordinacion_empleados2`
    FOREIGN KEY (`tecnico`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;