-- ============================================================================
-- SIGPE-INEN | MODULO ROL DE TURNOS (script idempotente: se puede ejecutar varias veces)
-- Base de datos: sigpe_inen
-- Contenido:
--   1) Catalogo oficial de codigos de turno (matriz_turno) con horas reales
--   2) Tabla estado_rol_servicio (guardado/bloqueo del rol por servicio y mes)
--   3) Normalizacion de horas/tipo en programacion_turno segun el catalogo
--   4) Faltantes (plazas por cubrir) y correcciones de datos de prueba
-- Nota: las horas decimales se leen como horas reales (7.25 = 7 h 15 min, 1.5 = 1 h 30 min).
-- ============================================================================
USE sigpe_inen;
SET NAMES utf8mb4;

-- 1) CATALOGO DE CODIGOS DE TURNO -------------------------------------------
INSERT INTO matriz_turno (codigo, descripcion, hora_inicio, hora_fin, tipo_guardia, total_horas) VALUES
('167','Turno 06:00 - 18:00','06:00:00','18:00:00','DIURNA',12.00),
('157','Turno 06:00 - 13:30','06:00:00','13:30:00','DIURNA',7.50),
('13','Turno 06:00 - 12:00','06:00:00','12:00:00','DIURNA',6.00),
('161','Turno 06:30 - 19:00','06:30:00','19:00:00','DIURNA',13.50),
('162','Turno 06:30 - 18:30','06:30:00','18:30:00','DIURNA',12.00),
('163','Turno 06:30 - 14:00','06:30:00','14:00:00','DIURNA',8.50),
('24','Turno 06:30 - 12:30','06:30:00','12:30:00','DIURNA',6.00),
('75','Turno 06:30 - 13:30','06:30:00','13:30:00','DIURNA',7.50),
('86','Turno 07:00 - 19:30','07:00:00','19:30:00','DIURNA',12.50),
('26','Turno 07:00 - 19:00','07:00:00','19:00:00','DIURNA',12.00),
('168','Turno 07:00 - 18:30','07:00:00','18:30:00','DIURNA',11.50),
('116','Turno 07:00 - 17:00','07:00:00','17:00:00','DIURNA',10.00),
('71','Turno 07:00 - 16:45','07:00:00','16:45:00','DIURNA',9.75),
('51','Turno 07:00 - 16:30','07:00:00','16:30:00','DIURNA',9.50),
('52','Turno 07:00 - 16:00','07:00:00','16:00:00','DIURNA',9.00),
('40','Turno 07:00 - 15:30','07:00:00','15:30:00','DIURNA',8.50),
('60','Turno 07:00 - 15:00','07:00:00','15:00:00','DIURNA',8.00),
('112','Turno 07:00 - 14:30','07:00:00','14:30:00','DIURNA',7.50),
('125','Turno 07:00 - 14:30','07:00:00','14:30:00','DIURNA',7.50),
('36','Turno 07:00 - 14:15','07:00:00','14:15:00','DIURNA',7.25),
('37','Turno 07:00 - 14:00','07:00:00','14:00:00','DIURNA',7.00),
('18','Turno 07:00 - 13:30','07:00:00','13:30:00','DIURNA',6.50),
('72','Turno 07:00 - 13:00','07:00:00','13:00:00','DIURNA',6.00),
('39','Turno 07:30 - 19:30','07:30:00','19:30:00','DIURNA',12.00),
('57','Turno 07:30 - 17:36','07:30:00','17:36:00','DIURNA',10.50),
('63','Turno 07:30 - 17:00','07:30:00','17:00:00','DIURNA',10.00),
('9','Turno 07:30 - 16:30','07:30:00','16:30:00','DIURNA',9.00),
('131','Turno 07:30 - 16:00','07:30:00','16:00:00','DIURNA',9.50),
('130','Turno 07:30 - 15:30','07:30:00','15:30:00','DIURNA',8.00),
('156','Turno 07:30 - 15:00','07:30:00','15:00:00','DIURNA',6.50),
('90','Turno 08:00 - 13:30','08:00:00','13:30:00','DIURNA',5.50),
('81','Turno 07:30 - 14:45','07:30:00','14:45:00','DIURNA',7.25),
('132','Turno 07:30 - 14:00','07:30:00','14:00:00','DIURNA',7.50),
('25','Turno 07:30 - 13:30','07:30:00','13:30:00','DIURNA',6.00),
('84','Turno 08:00 - 20:30','08:00:00','20:30:00','DIURNA',12.50),
('34','Turno 08:00 - 20:00','08:00:00','20:00:00','DIURNA',12.00),
('179','Turno 08:00 - 19:30','08:00:00','19:30:00','DIURNA',11.50),
('46','Turno 08:00 - 19:00','08:00:00','19:00:00','DIURNA',11.00),
('119','Turno 08:00 - 18:00','08:00:00','18:00:00','DIURNA',10.00),
('55','Turno 08:00 - 17:00','08:00:00','17:00:00','DIURNA',9.00),
('62','Turno 08:00 - 16:30','08:00:00','16:30:00','DIURNA',8.50),
('54','Turno 08:00 - 16:15','08:00:00','16:15:00','DIURNA',8.25),
('49','Turno 08:00 - 16:00','08:00:00','16:00:00','DIURNA',8.00),
('53','Turno 08:00 - 15:30','08:00:00','15:30:00','DIURNA',7.50),
('3','Turno 08:00 - 15:15','08:00:00','15:15:00','DIURNA',7.25),
('15','Turno 08:00 - 15:00','08:00:00','15:00:00','DIURNA',7.00),
('74','Turno 08:00 - 14:45','08:00:00','14:45:00','DIURNA',6.75),
('68','Turno 08:00 - 14:30','08:00:00','14:30:00','DIURNA',6.50),
('14','Turno 08:00 - 14:00','08:00:00','14:00:00','DIURNA',6.00),
('178','Turno 08:30 - 21:00','08:30:00','21:00:00','DIURNA',11.50),
('43','Turno 08:30 - 15:45','08:30:00','15:45:00','DIURNA',7.25),
('44','Turno 08:30 - 15:30','08:30:00','15:30:00','DIURNA',7.00),
('5','Turno 09:00 - 16:15','09:00:00','16:15:00','DIURNA',7.25),
('31','Turno 09:00 - 16:00','09:00:00','16:00:00','DIURNA',7.00),
('19','Turno 09:00 - 15:00','09:00:00','15:00:00','DIURNA',6.00),
('120','Turno 10:00 - 18:00','10:00:00','18:00:00','DIURNA',8.00),
('107','Turno 10:30 - 19:00','10:30:00','19:00:00','DIURNA',9.25),
('73','Turno 12:00 - 19:00','12:00:00','19:00:00','DIURNA',7.00),
('176','Turno 13:00 - 19:30','13:00:00','19:30:00','DIURNA',6.50),
('16','Turno 13:00 - 19:00','13:00:00','19:00:00','DIURNA',6.00),
('17','Turno 14:00 - 20:00','14:00:00','20:00:00','DIURNA',6.00),
('38','Turno 15:00 - 21:00','15:00:00','21:00:00','DIURNA',6.00),
('87','Turno 19:00 - 07:30','19:00:00','07:30:00','NOCTURNA',12.50),
('169','Turno 19:00 - 06:30','19:00:00','06:30:00','NOCTURNA',11.50),
('29','Turno 19:00 - 07:00','19:00:00','07:00:00','NOCTURNA',12.00),
('35','Turno 20:00 - 08:00','20:00:00','08:00:00','NOCTURNA',12.00),
('85','Turno 20:00 - 08:30','20:00:00','08:30:00','NOCTURNA',12.50),
('193','Turno 20:00 - 07:00','20:00:00','07:00:00','NOCTURNA',11.00),
('140','Turno 20:00 - 07:00','20:00:00','07:00:00','NOCTURNA',11.00),
('1','Turno 06:00 - 13:15','06:00:00','13:15:00','DIURNA',7.25),
('10','Turno 08:00 - 14:30','08:00:00','14:30:00','DIURNA',6.50),
('32','Turno 07:00 - 12:00','07:00:00','12:00:00','DIURNA',5.00),
('122','Turno 10:00 - 19:00','10:00:00','19:00:00','DIURNA',9.00),
('121','Turno 09:00 - 19:00','09:00:00','19:00:00','DIURNA',10.00),
('64','Turno 08:00 - 17:00','08:00:00','17:00:00','DIURNA',9.00),
('2','Turno 08:00 - 14:15','08:00:00','14:15:00','DIURNA',6.25),
('105','Turno 12:00 - 20:00','12:00:00','20:00:00','DIURNA',8.00),
('LC','Licencia con goce de haber',NULL,NULL,'AUSENTISMO',0.00),
('VC','Vacaciones',NULL,NULL,'AUSENTISMO',0.00),
('DM','Descanso médico',NULL,NULL,'AUSENTISMO',0.00),
('LM','Licencia por maternidad',NULL,NULL,'AUSENTISMO',0.00),
('LP','Licencia por paternidad',NULL,NULL,'AUSENTISMO',0.00),
('LSG','Licencia sin goce de haber',NULL,NULL,'AUSENTISMO',0.00),
('177','Turno 07:30 - 19:15','07:30:00','19:15:00','DIURNA',11.75),
('183','Turno 07:00 - 19:00','07:00:00','19:00:00','DIURNA',12.00),
('184','Turno 19:00 - 07:00','19:00:00','07:00:00','NOCTURNA',12.00),
('200','Turno 08:00 - 20:00','08:00:00','20:00:00','DIURNA',12.00)
ON DUPLICATE KEY UPDATE
  descripcion = VALUES(descripcion),
  hora_inicio = VALUES(hora_inicio),
  hora_fin    = VALUES(hora_fin),
  tipo_guardia = VALUES(tipo_guardia),
  total_horas = VALUES(total_horas);

UPDATE matriz_turno SET color_badge = CASE
  WHEN codigo = 'VC'  THEN '#16a34a'
  WHEN codigo = 'DM'  THEN '#dc2626'
  WHEN codigo = 'LC'  THEN '#eab308'
  WHEN codigo = 'LM'  THEN '#ec4899'
  WHEN codigo = 'LP'  THEN '#8b5cf6'
  WHEN codigo = 'LSG' THEN '#94a3b8'
  WHEN tipo_guardia = 'NOCTURNA' THEN '#312e81'
  ELSE '#0284c7' END;

-- 2) ESTADO (GUARDADO / BORRADOR) DEL ROL POR SERVICIO Y MES -----------------
-- Se usa la tabla estado_rol_servicio (ya existente en la BD):
--   estado = 'BORRADOR'  -> el rol se puede editar
--   estado = 'BLOQUEADO' -> rol guardado, no se pueden mover los turnos
CREATE TABLE IF NOT EXISTS estado_rol_servicio (
  id_estado_rol      INT NOT NULL AUTO_INCREMENT,
  id_servicio        INT NOT NULL,
  mes                INT NOT NULL,
  anio               INT NOT NULL,
  estado             ENUM('BORRADOR','BLOQUEADO') NOT NULL DEFAULT 'BORRADOR',
  modificado_por     INT DEFAULT NULL,
  fecha_modificacion TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_rol),
  UNIQUE KEY uk_serv_mes_anio (id_servicio, mes, anio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3) HORAS Y TIPO DE LOS TURNOS YA PROGRAMADOS SEGUN EL CATALOGO --------------
UPDATE programacion_turno pt
JOIN matriz_turno m ON m.codigo = pt.codigo_turno
SET pt.horas = m.total_horas,
    pt.tipo_guardia = m.tipo_guardia;

-- 4) FALTANTES (plazas por cubrir) Y CORRECCIONES --------------------------------
-- Los "TECNICA/O EN ENFERMERIA 01/02" de prueba pasan a ser faltantes del servicio 26
UPDATE personal SET regimen = 'FALTANTE', dni = 'F26T01', grupo_ocupacional = 'TECNICO' WHERE dni = '40100017';
UPDATE personal SET regimen = 'FALTANTE', dni = 'F26T02', grupo_ocupacional = 'TECNICO' WHERE dni = '40100020';

-- La supervisora se muestra solo como "SUPERVISORA I"
UPDATE personal SET cargo = 'SUPERVISORA I' WHERE dni = '09440099';

-- Corrige PEÑA OCUPA (la Ñ se habia guardado como '?')
UPDATE personal
SET apellidos = CONCAT('PE', CONVERT(UNHEX('C391') USING utf8mb4), 'A OCUPA')
WHERE dni = '40100007';

-- Asegura fecha de ingreso laboral en personal real y limpia en faltantes
UPDATE personal SET fecha_inicio_laboral = '2021-03-15' WHERE fecha_inicio_laboral IS NULL AND regimen <> 'FALTANTE';
UPDATE personal SET fecha_inicio_laboral = NULL WHERE regimen = 'FALTANTE';
