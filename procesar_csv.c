// Proyecto Integrador Unidad 4 - Estacion de monitoreo (Modulo C)
// Materia: Lenguajes de Interfaz (SCC-1014) - Unidad 4
// Alumnas: Natalia Lopez Ibarra y Frida Sofia Vega Vazquez
// Horario: 9:00 - 10:00 am y 8:00 - 9:00 am
// Docente: Dr. Jose Luis Medina Jimenez

#pragma runtime_checks("", off)
#pragma check_stack(off)
#pragma strict_gs_check(off)

int AgregarTexto(char* dst, int pos, const char* src) {
    while (*src) dst[pos++] = *src++;
    return pos;
}

int AgregarEntero(char* dst, int pos, int num) {
    char tmp[16];
    int d = 0;
    if (num == 0) { dst[pos++] = '0'; return pos; }
    while (num > 0) { tmp[d++] = (char)('0' + (num % 10)); num /= 10; }
    while (d > 0) dst[pos++] = tmp[--d];
    return pos;
}

// 1. Extrae SITIO e INTERVALO_MS de sensor.ini
int __stdcall AnalizarIni(const char* bufIni, char* sitioOut, int* intervaloOut) {
    int i = 0, j = 0, tieneSitio = 0;
    *intervaloOut = 2000;

    while (bufIni[i] != '\0') {
        if (bufIni[i] == 'S' && bufIni[i + 1] == 'I' && bufIni[i + 2] == 'T' && bufIni[i + 3] == 'I' && bufIni[i + 4] == 'O') {
            i += 5;
            while (bufIni[i] == ' ' || bufIni[i] == '=') i++;
            j = 0;
            while (bufIni[i] != '\0' && bufIni[i] != '\r' && bufIni[i] != '\n') {
                sitioOut[j++] = bufIni[i++];
            }
            while (j > 0 && sitioOut[j - 1] == ' ') j--;
            sitioOut[j] = '\0';
            tieneSitio = (j > 0);
        }
        else if (bufIni[i] == 'I' && bufIni[i + 1] == 'N' && bufIni[i + 2] == 'T' && bufIni[i + 3] == 'E' && bufIni[i + 4] == 'R' &&
            bufIni[i + 5] == 'V' && bufIni[i + 6] == 'A' && bufIni[i + 7] == 'L' && bufIni[i + 8] == 'O' && bufIni[i + 9] == '_' &&
            bufIni[i + 10] == 'M' && bufIni[i + 11] == 'S') {
            int val = 0;
            i += 12;
            while (bufIni[i] == ' ' || bufIni[i] == '=') i++;
            while (bufIni[i] >= '0' && bufIni[i] <= '9') {
                val = val * 10 + (bufIni[i++] - '0');
            }
            if (val > 0) *intervaloOut = val;
        }
        else {
            i++;
        }
    }
    return tieneSitio;
}

// 2. Arma resultados.csv y llena el arreglo de temperaturas para que ASM las imprima
int __stdcall ProcesarLecturas(const char* bufCsv, const char* sitio, char* bufRes, char* listaTemps) {
    int i = 0, posRes = 0, total = 0, t = 0;
    char temp[16];

    posRes = AgregarTexto(bufRes, posRes, "sitio,numero,temperatura_c\r\n");

    // Saltar encabezado
    while (bufCsv[i] != '\0' && bufCsv[i] != '\n') i++;
    if (bufCsv[i] == '\n') i++;

    while (1) {
        char c = bufCsv[i];
        if (c == '\0' || c == '\r' || c == '\n' || c == ' ') {
            if (t > 0) {
                int k;
                temp[t] = '\0';
                for (k = 0; k <= t; k++) listaTemps[total * 16 + k] = temp[k];
                total++;

                posRes = AgregarTexto(bufRes, posRes, sitio);
                posRes = AgregarTexto(bufRes, posRes, ",");
                posRes = AgregarEntero(bufRes, posRes, total);
                posRes = AgregarTexto(bufRes, posRes, ",");
                posRes = AgregarTexto(bufRes, posRes, temp);
                posRes = AgregarTexto(bufRes, posRes, "\r\n");
                t = 0;
            }
            if (c == '\0') break;
        }
        else if (t < 15) {
            temp[t++] = c;
        }
        i++;
    }
    bufRes[posRes] = '\0';
    return total;
}
