-- =============================================================================
-- SIGPE-INEN | Avance de Proyecto Final 3 (APF3) - Curso Integrador I & DWI
-- Script 03: Estructuración de Gestión del Personal, Ficha Complementaria
--            (Bienestar, Salud Ocupacional INEN, Locker) y Auditoría de Seguridad
-- Autor: Rodrigo Andrés Rubio Pillaca
-- =============================================================================

USE sigpe_inen;

-- 1. Limpieza de registros de prueba incompletos
DELETE FROM usuario WHERE id_personal IN (51, 52);
DELETE FROM personal WHERE id_personal IN (51, 52);

-- 2. Ampliación de la tabla personal para Formación, Idiomas y Ficha Complementaria
ALTER TABLE personal
    ADD COLUMN universidad_instituto VARCHAR(180) DEFAULT 'NO ESPECIFICADO',
    ADD COLUMN tramite_cep_esp1 VARCHAR(120) DEFAULT 'NO APLICA',
    ADD COLUMN ciclo_especialidad2 VARCHAR(20) DEFAULT NULL,
    ADD COLUMN tramite_cep_esp2 VARCHAR(120) DEFAULT 'NO APLICA',
    ADD COLUMN idiomas VARCHAR(255) DEFAULT 'ESPAÑOL (NATIVO)',
    ADD COLUMN estado_civil VARCHAR(40) DEFAULT 'POR COMPLETAR',
    ADD COLUMN numero_hijos INT DEFAULT 0,
    ADD COLUMN talla_chaqueta VARCHAR(15) DEFAULT 'POR COMPLETAR',
    ADD COLUMN talla_pantalon VARCHAR(15) DEFAULT 'POR COMPLETAR',
    ADD COLUMN es_personal_riesgo VARCHAR(5) DEFAULT 'NO',
    ADD COLUMN diagnostico_comorbilidad VARCHAR(255) DEFAULT 'NINGUNO',
    ADD COLUMN tiene_locker VARCHAR(5) DEFAULT 'NO',
    ADD COLUMN numero_locker VARCHAR(30) DEFAULT 'NINGUNO',
    ADD COLUMN condicion_locker VARCHAR(40) DEFAULT 'NO APLICA',
    ADD COLUMN ubicacion_locker VARCHAR(150) DEFAULT 'NO APLICA';

-- 3. Tabla de Auditoría de Seguridad (Trazabilidad CIA / Zero Trust - S06, S09 y S10)
CREATE TABLE IF NOT EXISTS auditoria_seguridad (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    fecha_hora DATETIME DEFAULT CURRENT_TIMESTAMP,
    usuario_actor VARCHAR(80) NOT NULL,
    modulo VARCHAR(80) NOT NULL,
    accion VARCHAR(100) NOT NULL,
    detalle VARCHAR(500) NOT NULL,
    nivel_seguridad VARCHAR(20) DEFAULT 'INFO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Normalización institucional en MAYÚSCULAS y reglas de negocio por Grupo Ocupacional
UPDATE personal SET nombres = UPPER(TRIM(nombres)), apellidos = UPPER(TRIM(apellidos));

UPDATE personal SET
    grupo_ocupacional = 'TECNICO',
    grado_academico = 'TITULADO TECNICO',
    carrera = 'TÉCNICA EN ENFERMERÍA',
    colegiatura_cep = '0000',
    estado_habilitacion = 'NO APLICA',
    tiene_especialidad = 'NO',
    tiene_especialidad2 = 'NO'
WHERE cargo LIKE '%TECNIC%ENFERMER%' OR cargo LIKE '%AUXILIAR ENFERMER%';

UPDATE personal SET
    grupo_ocupacional = 'ADMINISTRATIVO',
    colegiatura_cep = '0000',
    estado_habilitacion = 'NO APLICA',
    tiene_especialidad = 'NO',
    tiene_especialidad2 = 'NO'
WHERE cargo IN ('ASISTENTE ADMINISTRATIVA/O', 'AUXILIAR ADMINISTRATIVA/O', 'DIGITADOR/A', 'SECRETARIA/O', 'TECNICA/O EN ADMINISTRACION');

UPDATE personal SET codigo_marcaje = '0000' WHERE regimen = 'TERCERO';
UPDATE personal SET celular_institucional = '000000000' WHERE celular_institucional IS NULL OR celular_institucional = '' OR celular_institucional = 'NO CUENTA CON CELULAR INSTITUCIONAL';
