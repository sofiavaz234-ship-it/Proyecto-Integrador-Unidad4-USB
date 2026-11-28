// Proyecto Integrador Unidad 4 - Estacion de monitoreo (Modulo C)
// Materia: Lenguajes de Interfaz (SCC-1014) - Unidad 4
// Alumnas: Natalia Lopez Ibarra y Frida Sofia Vega Vazquez
// Horario: 9:00 - 10:00 am y 8:00 - 9:00 am
// Docente: Dr. Jose Luis Medina Jimenez

// Desactiva las comprobaciones de depuracion de C directamente desde el codigo
// para compilar con la plantilla de Irvine32 sin modificar propiedades del proyecto
#pragma runtime_checks("", off)
#pragma check_stack(off)
#pragma strict_gs_check(off)

// Agrega una cadena al final de bufferOut y devuelve la nueva posicion
int AgregarTexto(char* bufferOut, int pos, const char* texto) {
    int k = 0;
    while (texto[k] != '\0') {
        bufferOut[pos++] = texto[k++];
    }
    return pos;
}

// Convierte un entero positivo a texto y lo agrega a bufferOut
int AgregarEntero(char* bufferOut, int pos, int valor) {
    char digitos[16];
    int d = 0;
    if (valor == 0) {
        bufferOut[pos++] = '0';
        return pos;
    }
    while (valor > 0) {
        digitos[d++] = (char)('0' + (valor % 10));
        valor /= 10;
    }
    while (d > 0) {
        bufferOut[pos++] = digitos[--d];
    }
    return pos;
}

// Recibe el contenido de lecturas.csv y el nombre del sitio desde ensamblador,
// construye el texto completo para resultados.csv y devuelve el total de lecturas validas.
int __stdcall ConstruirResultadosCSV(const char* bufferCsv, const char* sitio, char* bufferOut) {
    int i = 0;
    int posOut = 0;
    int numero = 0;
    char temp[32];
    int t = 0;

    // Escribir encabezado de resultados.csv
    posOut = AgregarTexto(bufferOut, posOut, "sitio,numero,temperatura_c\r\n");

    // Saltar la primera linea (encabezado "temperatura_c")
    while (bufferCsv[i] != '\0' && bufferCsv[i] != '\n') {
        i++;
    }
    if (bufferCsv[i] == '\n') {
        i++;
    }

    // Recorrer caracter por caracter el resto del archivo CSV
    while (bufferCsv[i] != '\0') {
        char c = bufferCsv[i];
        if (c == '\r' || c == '\n' || c == ' ') {
            if (t > 0) {
                temp[t] = '\0';
                numero++;
                posOut = AgregarTexto(bufferOut, posOut, sitio);
                posOut = AgregarTexto(bufferOut, posOut, ",");
                posOut = AgregarEntero(bufferOut, posOut, numero);
                posOut = AgregarTexto(bufferOut, posOut, ",");
                posOut = AgregarTexto(bufferOut, posOut, temp);
                posOut = AgregarTexto(bufferOut, posOut, "\r\n");
                t = 0;
            }
        }
        else {
            if (t < 30) {
                temp[t++] = c;
            }
        }
        i++;
    }

    // Por si la ultima linea del CSV no termina con salto de linea
    if (t > 0) {
        temp[t] = '\0';
        numero++;
        posOut = AgregarTexto(bufferOut, posOut, sitio);
        posOut = AgregarTexto(bufferOut, posOut, ",");
        posOut = AgregarEntero(bufferOut, posOut, numero);
        posOut = AgregarTexto(bufferOut, posOut, ",");
        posOut = AgregarTexto(bufferOut, posOut, temp);
        posOut = AgregarTexto(bufferOut, posOut, "\r\n");
    }

    bufferOut[posOut] = '\0';
    return numero;
}
