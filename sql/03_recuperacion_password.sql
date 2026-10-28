-- =============================================================================
-- SIGPE-INEN · Módulo de Recuperación de Contraseña por Correo (Modo Híbrido)
-- =============================================================================
USE sigpe_inen;

-- 1. Columna de correo electrónico en la tabla personal
SET @col_correo = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = 'sigpe_inen' AND TABLE_NAME = 'personal' AND COLUMN_NAME = 'correo'
);
SET @sql_correo = IF(@col_correo = 0,
    'ALTER TABLE personal ADD COLUMN correo VARCHAR(120) DEFAULT NULL AFTER celular_institucional',
    'SELECT 1');
PREPARE stmt FROM @sql_correo;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2. Columnas para código de recuperación de 6 dígitos y su expiración en usuario
SET @col_cod = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = 'sigpe_inen' AND TABLE_NAME = 'usuario' AND COLUMN_NAME = 'codigo_recuperacion'
);
SET @sql_cod = IF(@col_cod = 0,
    'ALTER TABLE usuario ADD COLUMN codigo_recuperacion VARCHAR(10) DEFAULT NULL, ADD COLUMN expiracion_codigo DATETIME DEFAULT NULL',
    'SELECT 1');
PREPARE stmt2 FROM @sql_cod;
EXECUTE stmt2;
DEALLOCATE PREPARE stmt2;

-- 3. Poblar correos institucionales por defecto para el personal existente
UPDATE personal p
LEFT JOIN usuario u ON u.id_personal = p.id_personal
SET p.correo = CASE
    WHEN u.nombre_usuario IS NOT NULL AND u.nombre_usuario <> '' THEN CONCAT(LOWER(u.nombre_usuario), '@inen.sld.pe')
    ELSE CONCAT(LOWER(SUBSTRING_INDEX(p.nombres, ' ', 1)), '.', LOWER(SUBSTRING_INDEX(p.apellidos, ' ', 1)), '@inen.sld.pe')
END
WHERE p.correo IS NULL AND p.regimen <> 'FALTANTE';

-- 4. Tabla opcional de configuración SMTP (para guardar el Gmail remitente y App Password desde la interfaz)
CREATE TABLE IF NOT EXISTS config_smtp (
    id INT PRIMARY KEY DEFAULT 1,
    smtp_host VARCHAR(100) NOT NULL DEFAULT 'smtp.gmail.com',
    smtp_port INT NOT NULL DEFAULT 465,
    smtp_user VARCHAR(120) DEFAULT '',
    smtp_pass VARCHAR(120) DEFAULT '',
    actualizado_en DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT IGNORE INTO config_smtp (id, smtp_host, smtp_port, smtp_user, smtp_pass)
VALUES (1, 'smtp.gmail.com', 465, '', '');
