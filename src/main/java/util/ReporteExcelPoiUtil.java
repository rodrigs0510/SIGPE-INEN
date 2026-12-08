package util;

import Modelo.Personal;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.List;
import org.apache.commons.lang3.StringUtils;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;

/**
 * Generador de Reportes Institucionales en Excel utilizando Apache POI (Semana 10 - APF3).
 * Cumple con el principio de Responsabilidad Unica (SRP - SOLID).
 */
public final class ReporteExcelPoiUtil {

    private ReporteExcelPoiUtil() {
    }

    /**
     * Genera un archivo Excel (.xls) con el padron completo del Directorio de Personal del INEN.
     */
    public static byte[] generarExcelDirectorioPersonal(List<Personal> lista) throws IOException {
        try (Workbook workbook = new HSSFWorkbook();
             ByteArrayOutputStream out = new ByteArrayOutputStream()) {

            Sheet sheet = workbook.createSheet("Directorio Personal INEN");

            // Estilo de cabecera institucional azul INEN
            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerFont.setColor(IndexedColors.WHITE.getIndex());
            headerStyle.setFont(headerFont);
            headerStyle.setFillForegroundColor(IndexedColors.DARK_BLUE.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            headerStyle.setAlignment(HorizontalAlignment.CENTER);
            headerStyle.setBorderBottom(BorderStyle.THIN);

            // Estilo de celdas de datos
            CellStyle dataStyle = workbook.createCellStyle();
            dataStyle.setBorderBottom(BorderStyle.THIN);
            dataStyle.setBorderTop(BorderStyle.THIN);
            dataStyle.setBorderLeft(BorderStyle.THIN);
            dataStyle.setBorderRight(BorderStyle.THIN);

            String[] columnas = {
                "N\u00b0", "TIPO DOC", "N\u00b0 DOCUMENTO", "APELLIDOS Y NOMBRES", "GENERO",
                "GRUPO OCUPACIONAL", "PLAZA / CARGO INEN", "TIPO DE CONTRATO",
                "COD. MARCAJE", "COLEGIATURA CEP", "ESTADO CEP", "VIGENCIA CEP",
                "GRADO ACADEMICO", "CARRERA", "ESPECIALIDAD 1", "ESTADO ESP. 1",
                "IDIOMAS", "CELULAR PERSONAL", "CELULAR EMERGENCIA", "CORREO",
                "PERSONAL RIESGO INEN", "COMORBILIDAD", "LOCKER ASIGNADO"
            };

            Row headerRow = sheet.createRow(0);
            for (int i = 0; i < columnas.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(columnas[i]);
                cell.setCellStyle(headerStyle);
            }

            int rowIdx = 1;
            if (lista != null) {
                for (Personal p : lista) {
                    Row row = sheet.createRow(rowIdx);
                    crearCelda(row, 0, String.valueOf(rowIdx), dataStyle);
                    crearCelda(row, 1, StringUtils.defaultIfBlank(p.getTipoDocumento(), "DNI"), dataStyle);
                    crearCelda(row, 2, StringUtils.defaultIfBlank(p.getDni(), "-"), dataStyle);
                    crearCelda(row, 3, p.getNombreCompletoApellidosNombres(), dataStyle);
                    crearCelda(row, 4, StringUtils.defaultIfBlank(p.getSexo(), "-"), dataStyle);
                    crearCelda(row, 5, StringUtils.defaultIfBlank(p.getGrupoOcupacional(), "-"), dataStyle);
                    crearCelda(row, 6, StringUtils.defaultIfBlank(p.getCargo(), "-"), dataStyle);
                    crearCelda(row, 7, StringUtils.defaultIfBlank(p.getRegimen(), "-"), dataStyle);
                    crearCelda(row, 8, StringUtils.defaultIfBlank(p.getCodigoMarcaje(), "0000"), dataStyle);
                    crearCelda(row, 9, StringUtils.defaultIfBlank(p.getColegiaturaCep(), "0000"), dataStyle);
                    crearCelda(row, 10, StringUtils.defaultIfBlank(p.getEstadoHabilitacion(), "NO APLICA"), dataStyle);
                    crearCelda(row, 11, StringUtils.defaultIfBlank(p.getVigenciaHabilitacion(), "NO APLICA"), dataStyle);
                    crearCelda(row, 12, StringUtils.defaultIfBlank(p.getGradoAcademico(), "-"), dataStyle);
                    crearCelda(row, 13, StringUtils.defaultIfBlank(p.getCarrera(), "-"), dataStyle);
                    crearCelda(row, 14, "SI".equalsIgnoreCase(p.getTieneEspecialidad()) ? StringUtils.defaultIfBlank(p.getEspecialidad1(), "-") : "NO APLICA", dataStyle);
                    crearCelda(row, 15, "SI".equalsIgnoreCase(p.getTieneEspecialidad()) ? StringUtils.defaultIfBlank(p.getEstadoEspecialidad1(), "-") : "NO APLICA", dataStyle);
                    crearCelda(row, 16, StringUtils.defaultIfBlank(p.getIdiomas(), "ESPA\u00d1OL (NATIVO)"), dataStyle);
                    crearCelda(row, 17, StringUtils.defaultIfBlank(p.getCelularPersonal(), "-"), dataStyle);
                    crearCelda(row, 18, StringUtils.defaultIfBlank(p.getCelularEmergencia(), "-"), dataStyle);
                    crearCelda(row, 19, StringUtils.defaultIfBlank(p.getCorreo(), "-"), dataStyle);
                    crearCelda(row, 20, StringUtils.defaultIfBlank(p.getEsPersonalRiesgo(), "NO"), dataStyle);
                    crearCelda(row, 21, "SI".equalsIgnoreCase(p.getEsPersonalRiesgo()) ? StringUtils.defaultIfBlank(p.getDiagnosticoComorbilidad(), "-") : "NINGUNO", dataStyle);
                    crearCelda(row, 22, "SI".equalsIgnoreCase(p.getTieneLocker()) ? (StringUtils.defaultIfBlank(p.getNumeroLocker(), "") + " - " + StringUtils.defaultIfBlank(p.getUbicacionLocker(), "")) : "NO", dataStyle);
                    rowIdx++;
                }
            }

            for (int i = 0; i < columnas.length; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(out);
            return out.toByteArray();
        }
    }

    private static void crearCelda(Row row, int col, String valor, CellStyle style) {
        Cell cell = row.createCell(col);
        cell.setCellValue(valor != null ? valor : "");
        cell.setCellStyle(style);
    }
}
