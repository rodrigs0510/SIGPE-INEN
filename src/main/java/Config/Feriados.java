package Config;

import java.time.LocalDate;

/**
 * Feriados nacionales del Peru usados para resaltar columnas en el rol de turnos.
 * Incluye los feriados de fecha fija y Jueves/Viernes Santo (calculados por a\u00f1o).
 * Para agregar o quitar un feriado basta editar la matriz FIJOS.
 */
public final class Feriados {

    // {mes, dia}
    private static final int[][] FIJOS = {
        {1, 1},    // A\u00f1o Nuevo
        {5, 1},    // Dia del Trabajo
        {6, 7},    // Batalla de Arica y Dia de la Bandera
        {6, 29},   // San Pedro y San Pablo
        {7, 23},   // Dia de la Fuerza Aerea del Peru
        {7, 28},   // Fiestas Patrias
        {7, 29},   // Fiestas Patrias
        {8, 6},    // Batalla de Junin
        {8, 30},   // Santa Rosa de Lima
        {10, 8},   // Combate de Angamos
        {11, 1},   // Todos los Santos
        {12, 8},   // Inmaculada Concepcion
        {12, 9},   // Batalla de Ayacucho
        {12, 25}   // Navidad
    };

    private Feriados() {
    }

    public static boolean esFeriado(int anio, int mes, int dia) {
        for (int[] f : FIJOS) {
            if (f[0] == mes && f[1] == dia) {
                return true;
            }
        }
        LocalDate pascua = domingoDePascua(anio);
        LocalDate fecha = LocalDate.of(anio, mes, dia);
        return fecha.equals(pascua.minusDays(3)) || fecha.equals(pascua.minusDays(2));
    }

    // Algoritmo gregoriano anonimo (Meeus/Jones/Butcher)
    private static LocalDate domingoDePascua(int y) {
        int a = y % 19;
        int b = y / 100;
        int c = y % 100;
        int d = b / 4;
        int e = b % 4;
        int f = (b + 8) / 25;
        int g = (b - f + 1) / 3;
        int h = (19 * a + b - d - g + 15) % 30;
        int i = c / 4;
        int k = c % 4;
        int l = (32 + 2 * e + 2 * i - h - k) % 7;
        int m = (a + 11 * h + 22 * l) / 451;
        int mes = (h + l - 7 * m + 114) / 31;
        int dia = ((h + l - 7 * m + 114) % 31) + 1;
        return LocalDate.of(y, mes, dia);
    }
}
