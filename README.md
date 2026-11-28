# Proyecto Integrador Unidad 4: Estación de Monitoreo (Simulado con USB)

* **Asignatura:** Lenguajes de Interfaz (SCC-1014) — Unidad 4. Programación de dispositivos
* **Integrantes:**
  * Natalia López Ibarra (Horario: 9:00 - 10:00 am)
  * Frida Sofía Vega Vázquez (Horario: 8:00 - 9:00 am)
* **Docente:** Dr. José Luis Medina Jiménez

## Descripción
Sistema de monitoreo de temperatura desarrollado mediante **programación híbrida (Ensamblador MASM x86 con Irvine32 + Lenguaje C)**. Detecta automáticamente la conexión física de una memoria USB mediante máscaras de bits (`GetLogicalDrives`), lee su configuración (`sensor.ini`) y mediciones (`lecturas.csv`), muestra cada lectura en una posición fija de la consola con códigos de color por estado y genera `resultados.csv` en la raíz de la misma memoria USB.

## Archivos incluidos en el repositorio
* `main.asm`: Programa principal en ensamblador x86 (detección USB, control de cursor y color con `Gotoxy`/`SetTextColor`, y manejo de archivos).
* `procesar_csv.c`: Módulo en C enlazado mediante `__stdcall` encargado de estructurar el formato final de salida (`sitio,numero,temperatura_c`).
* `sensor.ini`: Perfil de configuración del sitio y el intervalo de muestreo en milisegundos.
* `lecturas.csv`: Archivo de entrada con las mediciones simuladas de temperatura.
* `resultados.csv`: Archivo de salida generado automáticamente en la memoria USB tras una sesión exitosa.
