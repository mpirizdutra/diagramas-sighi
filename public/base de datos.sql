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
    ON UPDATE NO ACTION)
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




🔄 FLUJO COMPLETO DEL INVENTARIO
1️⃣ CONFIGURACIÓN INICIAL
Primero debes cargar tu catálogo y definir dónde guardas las cosas:
sql-- Crear almacenes
INSERT INTO almacenes (iddependencia, nombre, responsable_idempleado)
VALUES (1, 'Almacén Central Hospital Norte', 15);

-- Crear repuestos en el catálogo
INSERT INTO repuestos (codigo, nombre, categoria, unidad_medida, stock_minimo, precio_referencia)
VALUES 
  ('FILT-001', 'Filtro HEPA para Autoclave', 'Filtros', 'UNIDAD', 5, 2500.00),
  ('LAMP-220', 'Lámpara LED Quirófano 220V', 'Iluminación', 'UNIDAD', 3, 1800.00),
  ('CABL-USB', 'Cable USB Tipo C 2m', 'Cables', 'UNIDAD', 10, 350.00);

-- Definir stock inicial por almacén
INSERT INTO inventarioRepuestos (idrepuesto, idalmacen, cantidad, ubicacion_estante)
VALUES 
  (1, 1, 8, 'Estante A-2'),   -- Tengo 8 filtros
  (2, 1, 4, 'Estante B-1'),   -- Tengo 4 lámparas
  (3, 1, 15, 'Estante C-3');  -- Tengo 15 cables

2️⃣ ENTRADA DE REPUESTOS (Compra nueva)
Cuando llega mercadería del proveedor:
sql-- 1. Registrar el movimiento de ENTRADA
INSERT INTO movimientosRepuestos 
  (idrepuesto, idalmacen, tipo_movimiento, cantidad, idempleado, motivo, documento_referencia)
VALUES 
  (1, 1, 'ENTRADA', 10, 15, 'Compra mensual', 'FACTURA-A-0012345');

-- 2. Esto AUTOMÁTICAMENTE debe actualizar el stock
-- (puedes hacerlo con un TRIGGER o manualmente)
UPDATE inventarioRepuestos 
SET cantidad = cantidad + 10 
WHERE idrepuesto = 1 AND idalmacen = 1;
Ahora tenés: 8 + 10 = 18 filtros

3️⃣ SALIDA DE REPUESTOS (Uso en mantenimiento)
Cuando un técnico usa repuestos en una solicitud:
sql-- Supongamos que el técnico usa 2 filtros en la solicitud #45
-- 1. Registrar SALIDA vinculada a la solicitud
INSERT INTO movimientosRepuestos 
  (idrepuesto, idalmacen, tipo_movimiento, cantidad, idsolicitud, idempleado, motivo)
VALUES 
  (1, 1, 'SALIDA', -2, 45, 28, 'Cambio de filtros en Autoclave Sala 3');

-- 2. Actualizar stock (restando)
UPDATE inventarioRepuestos 
SET cantidad = cantidad - 2 
WHERE idrepuesto = 1 AND idalmacen = 1;

-- 3. Registrar el costo en la solicitud
INSERT INTO costos (idsolicitud, concepto, tipo, monto, fecha)
VALUES (45, 'Filtros HEPA x2', 'REPUESTO', 5000.00, CURDATE());
Ahora tenés: 18 - 2 = 16 filtros

4️⃣ CONSULTAR STOCK ACTUAL
Stock total por repuesto en todos los almacenes:
sqlSELECT 
  r.codigo,
  r.nombre,
  r.stock_minimo,
  SUM(i.cantidad) AS stock_total,
  CASE 
    WHEN SUM(i.cantidad) <= r.stock_minimo THEN 'ALERTA: BAJO STOCK'
    ELSE 'OK'
  END AS estado
FROM repuestos r
LEFT JOIN inventarioRepuestos i ON r.idrepuesto = i.idrepuesto
GROUP BY r.idrepuesto;
Resultado:
codigonombrestock_minimostock_totalestadoFILT-001Filtro HEPA516OKLAMP-220Lámpara LED34OKCABL-USBCable USB1015OK

5️⃣ ALERTAS DE STOCK BAJO
Repuestos que necesitan reposición:
sqlSELECT 
  r.codigo,
  r.nombre,
  r.stock_minimo AS minimo_requerido,
  IFNULL(SUM(i.cantidad), 0) AS stock_actual,
  (r.stock_minimo - IFNULL(SUM(i.cantidad), 0)) AS faltante,
  a.nombre AS almacen
FROM repuestos r
LEFT JOIN inventarioRepuestos i ON r.idrepuesto = i.idrepuesto
LEFT JOIN almacenes a ON i.idalmacen = a.idalmacen
WHERE r.activo = 1
GROUP BY r.idrepuesto, a.idalmacen
HAVING stock_actual <= minimo_requerido
ORDER BY faltante DESC;

6️⃣ HISTORIAL COMPLETO DE UN REPUESTO
Ver todos los movimientos de un repuesto específico:
sqlSELECT 
  m.fecha,
  m.tipo_movimiento,
  m.cantidad,
  m.motivo,
  CONCAT(e.nombre, ' ', e.apellido) AS quien_movio,
  s.idsolicitud,
  a.nombre AS almacen,
  -- Stock después del movimiento (calculado)
  @stock := @stock + m.cantidad AS stock_resultante
FROM movimientosRepuestos m
JOIN empleados e ON m.idempleado = e.idempleados
JOIN almacenes a ON m.idalmacen = a.idalmacen
LEFT JOIN solicitud s ON m.idsolicitud = s.idsolicitud
CROSS JOIN (SELECT @stock := 0) AS init
WHERE m.idrepuesto = 1  -- Filtro HEPA
ORDER BY m.fecha ASC;
Resultado:
fechatipocantidadmotivoquienstock_resultante2025-01-15ENTRADA8Stock inicialJuan Pérez82025-02-01ENTRADA10CompraJuan Pérez182025-02-10SALIDA-2Solicitud #45María López16

7️⃣ TRANSFERENCIA ENTRE ALMACENES
Si tenés múltiples almacenes y querés mover stock:
sql-- Sacar del almacén 1
INSERT INTO movimientosRepuestos 
  (idrepuesto, idalmacen, tipo_movimiento, cantidad, idempleado, motivo)
VALUES 
  (1, 1, 'TRANSFERENCIA', -5, 15, 'Transferencia a Hospital Sur');

UPDATE inventarioRepuestos 
SET cantidad = cantidad - 5 
WHERE idrepuesto = 1 AND idalmacen = 1;

-- Meter en el almacén 2
INSERT INTO movimientosRepuestos 
  (idrepuesto, idalmacen, tipo_movimiento, cantidad, idempleado, motivo)
VALUES 
  (1, 2, 'TRANSFERENCIA', 5, 15, 'Recibido de Hospital Norte');

UPDATE inventarioRepuestos 
SET cantidad = cantidad + 5 
WHERE idrepuesto = 1 AND idalmacen = 2;

8️⃣ AJUSTES DE INVENTARIO
Para correcciones (pérdidas, roturas, conteos físicos):
sqlINSERT INTO movimientosRepuestos 
  (idrepuesto, idalmacen, tipo_movimiento, cantidad, idempleado, motivo)
VALUES 
  (1, 1, 'AJUSTE', -1, 15, 'Filtro dañado en transporte interno');

UPDATE inventarioRepuestos 
SET cantidad = cantidad - 1 
WHERE idrepuesto = 1 AND idalmacen = 1;

🎯 RESUMEN DEL FLUJO
COMPRA → [ENTRADA] → Stock ⬆️
USO EN MANTENIMIENTO → [SALIDA] → Stock ⬇️ + Registro en costos
TRANSFERENCIA → [SALIDA Origen + ENTRADA Destino] → Redistribución
AJUSTE → Corrección por pérdida/rotura/conteo

⚡ AUTOMATIZACIÓN CON TRIGGERS
¿Quieres que te arme triggers para que el stock se actualice automáticamente cuando insertes movimientos? Así no tenés que hacer el UPDATE manual cada vez.
¿Te armo los triggers y algunas vistas útiles para consultas rápidas?
---

## **🤔 DISEÑO ACTUAL: `idalmacen` en movimientosRepuestos**

```sql
movimientosRepuestos:
- idrepuesto
- idalmacen  ← Aquí está
- cantidad
```

### **Ventajas:**
1. **Más simple y directo**: Registras "moví X cantidad del repuesto Y en el almacén Z"
2. **Independiente de inventarioRepuestos**: Si borrás o modificás un registro de inventario, el historial de movimientos NO se ve afectado
3. **Auditoría pura**: El historial es independiente del estado actual del stock
4. **Menos JOINs**: Para saber movimientos solo necesitas `repuesto + almacen`

### **Desventaja:**
- Tenés **redundancia**: `idrepuesto + idalmacen` se repite en ambas tablas

---

## **🔄 DISEÑO ALTERNATIVO: `idinventario` en movimientosRepuestos**

```sql
movimientosRepuestos:
- idinventario  ← Referencia directa
- cantidad
```

### **Ventajas:**
1. **Sin redundancia**: No repetís la combinación `repuesto + almacén`
2. **Relación más "pura"**: Cada movimiento apunta directamente al registro de stock
3. **Más normalizado**: Técnicamente más correcto desde el punto de vista de bases de datos

### **Desventajas:**
1. **Dependencia fuerte**: Si eliminás un registro de `inventarioRepuestos`, perdés la referencia en movimientos
2. **Más complejo**: Para obtener el almacén o repuesto necesitás hacer JOIN con `inventarioRepuestos`
3. **Historial frágil**: El historial depende de que exista el registro de inventario

---

## **💡 ¿CUÁL ES MEJOR PARA TU CASO?**

Para un **sistema hospitalario de mantenimiento**, te recomiendo **MANTENER el diseño actual** (`idalmacen`) por estas razones:

### **1. Auditoría robusta**
Si algún día necesitás "rehacer" el inventario desde cero (por error o migración), podés recalcular todo desde `movimientosRepuestos`:

```sql
-- Reconstruir inventario desde movimientos
SELECT 
  idrepuesto, 
  idalmacen, 
  SUM(cantidad) AS stock_calculado
FROM movimientosRepuestos
GROUP BY idrepuesto, idalmacen;
```

### **2. Historial indestructible**
Aunque borres registros de `inventarioRepuestos`, el historial permanece intacto.

### **3. Queries más simples**
```sql
-- Con idalmacen (actual)
SELECT * FROM movimientosRepuestos WHERE idalmacen = 1;

-- Con idinventario (alternativo)
SELECT m.* 
FROM movimientosRepuestos m
JOIN inventarioRepuestos i ON m.idinventario = i.idinventario
WHERE i.idalmacen = 1;
```

---

## **⚠️ PROBLEMA POTENCIAL DEL DISEÑO ACTUAL**

Hay un **riesgo** en el diseño actual: **¿Qué pasa si insertás un movimiento ANTES de crear el registro en inventarioRepuestos?**

```sql
-- Esto podría fallar:
INSERT INTO movimientosRepuestos (idrepuesto, idalmacen, cantidad, ...)
VALUES (999, 5, 10, ...);  -- ¿Existe la combinación repuesto 999 + almacén 5?
```

### **Solución: Constraint o Trigger**

Opción 1 - **Foreign Key compuesta** (NO SOPORTADA directamente en MySQL así):
```sql
-- Esto NO funciona en MySQL porque inventarioRepuestos 
-- no tiene PRIMARY KEY compuesta de (idrepuesto, idalmacen)
```

Opción 2 - **Trigger de validación**:
```sql
DELIMITER $$
CREATE TRIGGER before_insert_movimiento
BEFORE INSERT ON movimientosRepuestos
FOR EACH ROW
BEGIN
  DECLARE existe INT;
  
  SELECT COUNT(*) INTO existe
  FROM inventarioRepuestos
  WHERE idrepuesto = NEW.idrepuesto 
    AND idalmacen = NEW.idalmacen;
  
  IF existe = 0 THEN
    SIGNAL SQLSTATE '45000' 
    SET MESSAGE_TEXT = 'No existe registro en inventarioRepuestos para este repuesto/almacén';
  END IF;
END$$
DELIMITER ;
```

---

## **🎯 MI RECOMENDACIÓN FINAL**

**Mantené el diseño actual** (`idalmacen`) pero con estas mejoras:Agregué un **CHECK constraint** para que la cantidad nunca sea negativa.

---

## **📝 RESUMEN**

| Aspecto | Con `idalmacen` (actual) | Con `idinventario` |
|---------|-------------------------|-------------------|
| **Simplicidad** | ✅ Más simple | ❌ Más complejo |
| **Auditoría** | ✅ Historial independiente | ❌ Dependiente |
| **Normalización** | ⚠️ Redundancia aceptable | ✅ Más normalizado |
| **Queries** | ✅ Directos | ❌ Requieren JOINs |
| **Recomendado para SIGHI** | ✅ **SÍ** | ❌ No |

**Conclusión**: Para tu sistema de mantenimiento hospitalario, el diseño con `idalmacen` es más robusto y práctico. La "redundancia" es aceptable porque prioriza la integridad del historial sobre la normalización teórica.

¿Te quedó claro? ¿Quieres que ahora te arme los **triggers y procedures** para automatizar los updates de stock?