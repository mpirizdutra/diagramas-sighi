-- =====================================================
-- SIGHI - FUNCIONALIDADES EXTENDIDAS
-- =====================================================
-- Nuevas tablas para: Asignación de técnicos, Mantenimiento preventivo,
-- Costos, Inventario de repuestos, SLAs y Checklist

USE `SIGHI`;

-- -----------------------------------------------------
-- Table `SIGHI`.`tecnicos`
-- -----------------------------------------------------
-- Personal técnico especializado en distintas áreas
CREATE TABLE IF NOT EXISTS `SIGHI`.`tecnicos` (
  `idtecnicos` INT NOT NULL AUTO_INCREMENT,
  `idempleados` INT NOT NULL,
  `especialidad` JSON NOT NULL COMMENT 'Especialidades del técnico: ["electricidad", "plomeria", "equipos_medicos"]',
  `nivel` ENUM('JUNIOR', 'SEMI_SENIOR', 'SENIOR', 'ESPECIALISTA') NOT NULL DEFAULT 'JUNIOR',
  `disponible` TINYINT(1) NOT NULL DEFAULT 1,
  `fecha_ingreso` DATE NULL,
  PRIMARY KEY (`idtecnicos`),
  INDEX `fk_tecnicos_empleados1_idx` (`idempleados` ASC) VISIBLE,
  CONSTRAINT `fk_tecnicos_empleados1`
    FOREIGN KEY (`idempleados`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Personal técnico con especialidades específicas';


-- -----------------------------------------------------
-- Table `SIGHI`.`asignacionTecnicos`
-- -----------------------------------------------------
-- Asignación de técnicos a solicitudes específicas
CREATE TABLE IF NOT EXISTS `SIGHI`.`asignacionTecnicos` (
  `idasignacion` INT NOT NULL AUTO_INCREMENT,
  `idsolicitud` INT NOT NULL,
  `idtecnico` INT NOT NULL,
  `fecha_asignacion` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_inicio` DATETIME NULL COMMENT 'Cuando el técnico comienza el trabajo',
  `fecha_finalizacion` DATETIME NULL COMMENT 'Cuando completa el trabajo',
  `observaciones` TEXT NULL,
  `es_principal` TINYINT(1) NOT NULL DEFAULT 1 COMMENT 'Si es el técnico principal o auxiliar',
  PRIMARY KEY (`idasignacion`),
  INDEX `fk_asignacionTecnicos_solicitud1_idx` (`idsolicitud` ASC) VISIBLE,
  INDEX `fk_asignacionTecnicos_tecnicos1_idx` (`idtecnico` ASC) VISIBLE,
  CONSTRAINT `fk_asignacionTecnicos_solicitud1`
    FOREIGN KEY (`idsolicitud`)
    REFERENCES `SIGHI`.`solicitud` (`idsolicitud`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_asignacionTecnicos_tecnicos1`
    FOREIGN KEY (`idtecnico`)
    REFERENCES `SIGHI`.`tecnicos` (`idtecnicos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Relaciona técnicos con solicitudes de trabajo';


-- -----------------------------------------------------
-- Table `SIGHI`.`planMantenimientoPreventivo`
-- -----------------------------------------------------
-- Calendario de mantenimientos preventivos programados
CREATE TABLE IF NOT EXISTS `SIGHI`.`planMantenimientoPreventivo` (
  `idplan` INT NOT NULL AUTO_INCREMENT,
  `idequipo` INT NOT NULL,
  `tipo_mantenimiento` VARCHAR(100) NOT NULL COMMENT 'Ej: Calibración, Limpieza profunda, Cambio de filtros',
  `frecuencia_dias` INT NOT NULL COMMENT 'Cada cuántos días se debe realizar',
  `ultima_ejecucion` DATE NULL,
  `proxima_ejecucion` DATE NOT NULL,
  `activo` TINYINT(1) NOT NULL DEFAULT 1,
  `observaciones` TEXT NULL,
  PRIMARY KEY (`idplan`),
  INDEX `fk_planMantenimiento_equipos1_idx` (`idequipo` ASC) VISIBLE,
  INDEX `idx_proxima_ejecucion` (`proxima_ejecucion` ASC) VISIBLE,
  CONSTRAINT `fk_planMantenimiento_equipos1`
    FOREIGN KEY (`idequipo`)
    REFERENCES `SIGHI`.`equipos` (`idequipos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Programación de mantenimientos preventivos';


-- -----------------------------------------------------
-- Table `SIGHI`.`ejecucionMantenimientoPreventivo`
-- -----------------------------------------------------
-- Registro de ejecuciones de mantenimientos preventivos
CREATE TABLE IF NOT EXISTS `SIGHI`.`ejecucionMantenimientoPreventivo` (
  `idejecucion` INT NOT NULL AUTO_INCREMENT,
  `idplan` INT NOT NULL,
  `idtecnico` INT NULL,
  `fecha_programada` DATE NOT NULL,
  `fecha_ejecutada` DATETIME NULL,
  `estado` ENUM('PENDIENTE', 'EN_PROCESO', 'COMPLETADO', 'CANCELADO', 'REPROGRAMADO') NOT NULL DEFAULT 'PENDIENTE',
  `hallazgos` TEXT NULL COMMENT 'Problemas encontrados durante el mantenimiento',
  `acciones_realizadas` TEXT NULL,
  `fotos` JSON NULL COMMENT '["ruta1.jpg", "ruta2.jpg"]',
  PRIMARY KEY (`idejecucion`),
  INDEX `fk_ejecucionMP_plan1_idx` (`idplan` ASC) VISIBLE,
  INDEX `fk_ejecucionMP_tecnicos1_idx` (`idtecnico` ASC) VISIBLE,
  CONSTRAINT `fk_ejecucionMP_plan1`
    FOREIGN KEY (`idplan`)
    REFERENCES `SIGHI`.`planMantenimientoPreventivo` (`idplan`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_ejecucionMP_tecnicos1`
    FOREIGN KEY (`idtecnico`)
    REFERENCES `SIGHI`.`tecnicos` (`idtecnicos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Historial de ejecuciones de mantenimientos preventivos';


-- -----------------------------------------------------
-- Table `SIGHI`.`costos`
-- -----------------------------------------------------
-- Costos asociados a solicitudes de mantenimiento
CREATE TABLE IF NOT EXISTS `SIGHI`.`costos` (
  `idcosto` INT NOT NULL AUTO_INCREMENT,
  `idsolicitud` INT NOT NULL,
  `concepto` VARCHAR(200) NOT NULL COMMENT 'Descripción del gasto',
  `tipo` ENUM('MANO_OBRA', 'REPUESTO', 'MATERIAL', 'SERVICIO_EXTERNO', 'OTROS') NOT NULL,
  `monto` DECIMAL(10,2) NOT NULL,
  `moneda` VARCHAR(3) NOT NULL DEFAULT 'ARS' COMMENT 'Código ISO moneda (ARS, USD)',
  `fecha` DATE NOT NULL,
  `proveedor` VARCHAR(100) NULL,
  `numero_factura` VARCHAR(50) NULL,
  `aprobado` TINYINT(1) NULL DEFAULT 0,
  `observaciones` TEXT NULL,
  PRIMARY KEY (`idcosto`),
  INDEX `fk_costos_solicitud1_idx` (`idsolicitud` ASC) VISIBLE,
  CONSTRAINT `fk_costos_solicitud1`
    FOREIGN KEY (`idsolicitud`)
    REFERENCES `SIGHI`.`solicitud` (`idsolicitud`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Registro de costos por solicitud de mantenimiento';


-- -----------------------------------------------------
-- Table `SIGHI`.`almacenes`
-- -----------------------------------------------------
-- Ubicaciones físicas donde se almacenan repuestos
CREATE TABLE IF NOT EXISTS `SIGHI`.`almacenes` (
  `idalmacen` INT NOT NULL AUTO_INCREMENT,
  `iddependencia` INT NOT NULL,
  `nombre` VARCHAR(100) NOT NULL COMMENT 'Ej: Almacén Central, Depósito Planta Baja',
  `ubicacion_detallada` VARCHAR(200) NULL COMMENT 'Ubicación específica dentro de la dependencia',
  `responsable_idempleado` INT NULL,
  PRIMARY KEY (`idalmacen`),
  INDEX `fk_almacenes_dependencias1_idx` (`iddependencia` ASC) VISIBLE,
  INDEX `fk_almacenes_empleados1_idx` (`responsable_idempleado` ASC) VISIBLE,
  CONSTRAINT `fk_almacenes_dependencias1`
    FOREIGN KEY (`iddependencia`)
    REFERENCES `SIGHI`.`dependencias` (`iddependencias`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_almacenes_empleados1`
    FOREIGN KEY (`responsable_idempleado`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Almacenes donde se guardan repuestos';


-- -----------------------------------------------------
-- Table `SIGHI`.`repuestos`
-- -----------------------------------------------------
-- Catálogo de repuestos y materiales
CREATE TABLE IF NOT EXISTS `SIGHI`.`repuestos` (
  `idrepuesto` INT NOT NULL AUTO_INCREMENT,
  `codigo` VARCHAR(50) NOT NULL COMMENT 'Código interno o del fabricante',
  `nombre` VARCHAR(150) NOT NULL,
  `descripcion` TEXT NULL,
  `categoria` VARCHAR(50) NULL COMMENT 'Ej: Filtros, Cables, Fusibles, Lámparas',
  `unidad_medida` VARCHAR(20) NOT NULL COMMENT 'Ej: UNIDAD, METRO, LITRO, CAJA',
  `stock_minimo` INT NOT NULL DEFAULT 0 COMMENT 'Nivel mínimo antes de alertar',
  `precio_referencia` DECIMAL(10,2) NULL COMMENT 'Precio aproximado para presupuestos',
  `foto` VARCHAR(120) NULL,
  `compatible_equipos` JSON NULL COMMENT 'IDs de equipos compatibles: [1, 5, 23]',
  `activo` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`idrepuesto`),
  UNIQUE INDEX `codigo_UNIQUE` (`codigo` ASC) VISIBLE,
  INDEX `idx_categoria` (`categoria` ASC) VISIBLE)
ENGINE = InnoDB
COMMENT = 'Catálogo de repuestos y materiales';


-- -----------------------------------------------------
-- Table `SIGHI`.`inventarioRepuestos`
-- -----------------------------------------------------
-- Stock actual de repuestos por almacén
CREATE TABLE IF NOT EXISTS `SIGHI`.`inventarioRepuestos` (
  `idinventario` INT NOT NULL AUTO_INCREMENT,
  `idrepuesto` INT NOT NULL,
  `idalmacen` INT NOT NULL,
  `cantidad` INT NOT NULL DEFAULT 0,
  `ubicacion_estante` VARCHAR(50) NULL COMMENT 'Ej: Estante A-3, Nivel 2',
  `ultima_actualizacion` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`idinventario`),
  UNIQUE INDEX `unique_repuesto_almacen` (`idrepuesto` ASC, `idalmacen` ASC) VISIBLE,
  INDEX `fk_inventario_repuestos1_idx` (`idrepuesto` ASC) VISIBLE,
  INDEX `fk_inventario_almacenes1_idx` (`idalmacen` ASC) VISIBLE,
  CONSTRAINT `fk_inventario_repuestos1`
    FOREIGN KEY (`idrepuesto`)
    REFERENCES `SIGHI`.`repuestos` (`idrepuesto`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_inventario_almacenes1`
    FOREIGN KEY (`idalmacen`)
    REFERENCES `SIGHI`.`almacenes` (`idalmacen`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `check_cantidad_no_negativa` CHECK (`cantidad` >= 0)
)
ENGINE = InnoDB
COMMENT = 'Stock de repuestos por almacén';


-- -----------------------------------------------------
-- Table `SIGHI`.`movimientosRepuestos`
-- -----------------------------------------------------
-- Historial de entradas y salidas de repuestos
CREATE TABLE IF NOT EXISTS `SIGHI`.`movimientosRepuestos` (
  `idmovimiento` INT NOT NULL AUTO_INCREMENT,
  `idrepuesto` INT NOT NULL,
  `idalmacen` INT NOT NULL,
  `tipo_movimiento` ENUM('ENTRADA', 'SALIDA', 'AJUSTE', 'TRANSFERENCIA') NOT NULL,
  `cantidad` INT NOT NULL COMMENT 'Positivo para entradas, negativo para salidas',
  `idsolicitud` INT NULL COMMENT 'Si la salida es por una solicitud específica',
  `idempleado` INT NOT NULL COMMENT 'Quien realizó el movimiento',
  `fecha` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `motivo` VARCHAR(200) NULL,
  `documento_referencia` VARCHAR(100) NULL COMMENT 'Número de remito, factura, etc.',
  PRIMARY KEY (`idmovimiento`),
  INDEX `fk_movimientos_repuestos1_idx` (`idrepuesto` ASC) VISIBLE,
  INDEX `fk_movimientos_almacenes1_idx` (`idalmacen` ASC) VISIBLE,
  INDEX `fk_movimientos_solicitud1_idx` (`idsolicitud` ASC) VISIBLE,
  INDEX `fk_movimientos_empleados1_idx` (`idempleado` ASC) VISIBLE,
  INDEX `idx_fecha` (`fecha` ASC) VISIBLE,
  CONSTRAINT `fk_movimientos_repuestos1`
    FOREIGN KEY (`idrepuesto`)
    REFERENCES `SIGHI`.`repuestos` (`idrepuesto`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_movimientos_almacenes1`
    FOREIGN KEY (`idalmacen`)
    REFERENCES `SIGHI`.`almacenes` (`idalmacen`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_movimientos_solicitud1`
    FOREIGN KEY (`idsolicitud`)
    REFERENCES `SIGHI`.`solicitud` (`idsolicitud`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_movimientos_empleados1`
    FOREIGN KEY (`idempleado`)
    REFERENCES `SIGHI`.`empleados` (`idempleados`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Historial de movimientos de inventario';


-- -----------------------------------------------------
-- Table `SIGHI`.`sla`
-- -----------------------------------------------------
-- Definición de SLA (Service Level Agreement) por tipo de servicio
CREATE TABLE IF NOT EXISTS `SIGHI`.`sla` (
  `idsla` INT NOT NULL AUTO_INCREMENT,
  `tipo_servicio` ENUM('electrididad', 'carpinteria', 'Hidrosanitaria', 'Estructura', 'OTROS') NOT NULL,
  `nivel_urgencia` ENUM('BAJA', 'MEDIA', 'ALTA') NOT NULL,
  `tiempo_respuesta_horas` INT NOT NULL COMMENT 'Tiempo máximo para primera respuesta',
  `tiempo_resolucion_horas` INT NOT NULL COMMENT 'Tiempo máximo para resolver',
  `activo` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`idsla`),
  UNIQUE INDEX `unique_servicio_urgencia` (`tipo_servicio` ASC, `nivel_urgencia` ASC) VISIBLE)
ENGINE = InnoDB
COMMENT = 'Tiempos de respuesta según tipo de servicio y urgencia';


-- -----------------------------------------------------
-- Table `SIGHI`.`checklistMantenimiento`
-- -----------------------------------------------------
-- Procedimientos estándar por categoría de equipo
CREATE TABLE IF NOT EXISTS `SIGHI`.`checklistMantenimiento` (
  `idchecklist` INT NOT NULL AUTO_INCREMENT,
  `idcategoria` INT NOT NULL,
  `nombre` VARCHAR(100) NOT NULL COMMENT 'Ej: Mantenimiento Mensual Autoclave',
  `tipo` ENUM('PREVENTIVO', 'CORRECTIVO', 'INSPECCION') NOT NULL,
  `items` JSON NOT NULL COMMENT '[{"orden":1, "item":"Verificar presión", "obligatorio":true}, ...]',
  `tiempo_estimado_minutos` INT NULL,
  `activo` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`idchecklist`),
  INDEX `fk_checklist_categoria1_idx` (`idcategoria` ASC) VISIBLE,
  CONSTRAINT `fk_checklist_categoria1`
    FOREIGN KEY (`idcategoria`)
    REFERENCES `SIGHI`.`categoria` (`idcategoria`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Checklist de procedimientos por categoría de equipo';


-- -----------------------------------------------------
-- Table `SIGHI`.`ejecucionChecklist`
-- -----------------------------------------------------
-- Registro de ejecución de checklist en mantenimientos
CREATE TABLE IF NOT EXISTS `SIGHI`.`ejecucionChecklist` (
  `idejecucion` INT NOT NULL AUTO_INCREMENT,
  `idchecklist` INT NOT NULL,
  `idsolicitud` INT NULL COMMENT 'Solicitud de mantenimiento correctivo',
  `idejecucion_preventivo` INT NULL COMMENT 'Ejecución de mantenimiento preventivo',
  `idtecnico` INT NOT NULL,
  `fecha` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `items_completados` JSON NOT NULL COMMENT '[{"item_orden":1, "completado":true, "observacion":"OK"}, ...]',
  `aprobado` TINYINT(1) NULL,
  `observaciones_generales` TEXT NULL,
  PRIMARY KEY (`idejecucion`),
  INDEX `fk_ejecChecklist_checklist1_idx` (`idchecklist` ASC) VISIBLE,
  INDEX `fk_ejecChecklist_solicitud1_idx` (`idsolicitud` ASC) VISIBLE,
  INDEX `fk_ejecChecklist_ejecMP1_idx` (`idejecucion_preventivo` ASC) VISIBLE,
  INDEX `fk_ejecChecklist_tecnicos1_idx` (`idtecnico` ASC) VISIBLE,
  CONSTRAINT `fk_ejecChecklist_checklist1`
    FOREIGN KEY (`idchecklist`)
    REFERENCES `SIGHI`.`checklistMantenimiento` (`idchecklist`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_ejecChecklist_solicitud1`
    FOREIGN KEY (`idsolicitud`)
    REFERENCES `SIGHI`.`solicitud` (`idsolicitud`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_ejecChecklist_ejecMP1`
    FOREIGN KEY (`idejecucion_preventivo`)
    REFERENCES `SIGHI`.`ejecucionMantenimientoPreventivo` (`idejecucion`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_ejecChecklist_tecnicos1`
    FOREIGN KEY (`idtecnico`)
    REFERENCES `SIGHI`.`tecnicos` (`idtecnicos`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Registro de checklists ejecutados';


-- =====================================================
-- MEJORAS A TABLA EXISTENTE: solicitud
-- =====================================================
-- Agregar campo estado_actual para no consultar siempre historialEstados
ALTER TABLE `SIGHI`.`solicitud` 
ADD COLUMN `estado_actual` ENUM('PENDIENTE', 'ASIGNADA', 'EN_PROCESO', 'PAUSADA', 'COMPLETADA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE' AFTER `tipo`,
ADD COLUMN `fecha_limite` DATETIME NULL COMMENT 'Calculada según SLA' AFTER `fecha`;


-- =====================================================
-- MEJORAS A TABLA EXISTENTE: equipos
-- =====================================================
-- Agregar campos faltantes en equipos
ALTER TABLE `SIGHI`.`equipos`
ADD COLUMN `nombre` VARCHAR(100) NOT NULL AFTER `idCategoria`,
ADD COLUMN `numero_serie` VARCHAR(100) NULL AFTER `modelo`,
ADD COLUMN `fecha_adquisicion` DATE NULL AFTER `fecha`,
ADD COLUMN `vida_util_años` INT NULL AFTER `fecha_adquisicion`,
ADD COLUMN `criticidad` ENUM('BAJA', 'MEDIA', 'ALTA', 'CRITICA') NULL DEFAULT 'MEDIA' COMMENT 'Importancia del equipo para operación';


-- =====================================================
-- ÍNDICES ADICIONALES PARA OPTIMIZACIÓN
-- =====================================================
-- Mejorar performance en consultas frecuentes
CREATE INDEX idx_solicitud_estado ON `SIGHI`.`solicitud` (`estado_actual`, `niveUrgencia`);
CREATE INDEX idx_tecnicos_disponible ON `SIGHI`.`tecnicos` (`disponible`);
CREATE INDEX idx_repuestos_stock ON `SIGHI`.`inventarioRepuestos` (`cantidad`);