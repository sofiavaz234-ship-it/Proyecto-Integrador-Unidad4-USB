; Proyecto Integrador Unidad 4 - Estacion de monitoreo (simulado con USB)
; Materia: Lenguajes de Interfaz (SCC-1014) - Unidad 4
; Alumnas: Natalia Lopez Ibarra y Frida Sofia Vega Vazquez
; Horario: 9:00 - 10:00 am y 8:00 - 9:00 am
; Docente: Dr. Jose Luis Medina Jimenez

INCLUDE Irvine32.inc

GetLogicalDrives PROTO STDCALL
AnalizarIni      PROTO STDCALL, bufIni:PTR BYTE, sitioOut:PTR BYTE, intervaloOut:PTR DWORD
ProcesarLecturas PROTO STDCALL, bufCsv:PTR BYTE, sitio:PTR BYTE, bufRes:PTR BYTE, listaTemps:PTR BYTE

FILA_ESTADO EQU 5
COL_ESTADO  EQU 2

.data
    tituloApp    BYTE "=== ESTACION DE MONITOREO USB ===", 0
    msgEspera    BYTE "Esperando memoria USB...", 0
    msgDetectada BYTE "USB detectada: ", 0
    msgLeyendo   BYTE "Leyendo archivo...", 0
    msgLectura   BYTE "Lectura ", 0
    msgDosPuntos BYTE ": ", 0
    msgGrados    BYTE " C", 0
    msgFin       BYTE "Proceso terminado. Puede retirar la USB.", 0
    msgErrCsv    BYTE "Error al abrir lecturas.csv", 0
    msgErrEsc    BYTE "Error al escribir resultados.csv", 0

    rutaIni      BYTE "?:\sensor.ini", 0
    rutaCsv      BYTE "?:\lecturas.csv", 0
    rutaRes      BYTE "?:\resultados.csv", 0

    mascaraBase  DWORD 0
    bitActivo    DWORD 0
    unidadActiva BYTE 0

    sitio        BYTE 64 DUP(0)
    intervaloMs  DWORD 2000
    totalLec     DWORD 0
    hArchivo     DWORD ?

    bufIni       BYTE 512 DUP(0)
    bufCsv       BYTE 4096 DUP(0)
    bufRes       BYTE 8192 DUP(0)
    listaTemps   BYTE 2048 DUP(0)

.code
main PROC
    mov eax, white + (black * 16)
    call SetTextColor
    call Clrscr
    mov edx, OFFSET tituloApp
    call WriteString

    INVOKE GetLogicalDrives
    mov mascaraBase, eax

CicloPrincipal:
    cmp unidadActiva, 0
    jne EsperarRetiro

    mov edx, OFFSET msgEspera
    mov ebx, lightGray + (black * 16)
    call MostrarEstado

DetectarUSB:
    INVOKE GetLogicalDrives
    mov ecx, eax
    mov ebx, mascaraBase
    not ebx
    and eax, ebx
    jz PausaDetectar

    mov esi, 4
    mov bl, 'C'
BuscarLetra:
    test eax, esi
    jz SiguienteLetra

    mov rutaIni[0], bl
    push eax
    push ebx
    push ecx
    push esi
    mov edx, OFFSET rutaIni
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je NoTieneIni

    call CloseFile
    pop esi
    pop ecx
    pop ebx
    pop eax

    mov unidadActiva, bl
    mov bitActivo, esi
    mov rutaCsv[0], bl
    mov rutaRes[0], bl
    call EjecutarSesion
    jmp CicloPrincipal

NoTieneIni:
    pop esi
    pop ecx
    pop ebx
    pop eax
SiguienteLetra:
    shl esi, 1
    inc bl
    cmp bl, 'Z'
    jbe BuscarLetra
   

PausaDetectar:
    mov eax, 400
    call Delay
    jmp DetectarUSB

EsperarRetiro:
    INVOKE GetLogicalDrives
    test eax, bitActivo
    jnz SigueConectada
    mov unidadActiva, 0
    mov mascaraBase, eax
    jmp CicloPrincipal
SigueConectada:
    mov eax, 400
    call Delay
    jmp EsperarRetiro
main ENDP

MostrarEstado PROC
    push edx
    mov eax, lightGray + (black * 16)
    call SetTextColor
    mov dh, FILA_ESTADO
    mov dl, COL_ESTADO
    call Gotoxy
    mov ecx, 65
    mov al, ' '
Limp:
    call WriteChar
    loop Limp

    mov eax, ebx
    call SetTextColor
    mov dh, FILA_ESTADO
    mov dl, COL_ESTADO
    call Gotoxy
    pop edx
    call WriteString
    ret
MostrarEstado ENDP

CargarArchivo PROC
    push ecx                
    push edi                
    call OpenInputFile
    pop edi
    pop ecx                
    cmp eax, INVALID_HANDLE_VALUE
    je FalloCarga

    mov hArchivo, eax
    mov edx, edi            
    call ReadFromFile
    push eax                
    mov eax, hArchivo
    call CloseFile
    pop eax                
    mov BYTE PTR [edi + eax], 0
    ret
FalloCarga:
    mov eax, 0
    ret
CargarArchivo ENDP
EjecutarSesion PROC
    ; 1. Leer sensor.ini
    mov edx, OFFSET rutaIni
    mov edi, OFFSET bufIni
    mov ecx, 511
    call CargarArchivo
    cmp eax, 0
    je ErrorCsv

    INVOKE AnalizarIni, ADDR bufIni, ADDR sitio, ADDR intervaloMs
    cmp eax, 0
    je ErrorCsv

    ; 2. Mostrar USB detectada: <SITIO>
    mov edx, OFFSET msgDetectada
    mov ebx, lightCyan + (black * 16)
    call MostrarEstado
    mov edx, OFFSET sitio
    call WriteString
    mov eax, 1200
    call Delay

    ; 3. Leyendo archivo...
    mov edx, OFFSET msgLeyendo
    mov ebx, white + (blue * 16)
    call MostrarEstado
    mov eax, 1000
    call Delay

    ; 4. Abrir y procesar lecturas.csv
    mov edx, OFFSET rutaCsv
    mov edi, OFFSET bufCsv
    mov ecx, 4095
    call CargarArchivo
    cmp eax, 0
    je ErrorCsv

    INVOKE ProcesarLecturas, ADDR bufCsv, ADDR sitio, ADDR bufRes, ADDR listaTemps
    mov totalLec, eax
    cmp eax, 0
    je ErrorCsv

    ; 5. Mostrar lecturas una por una
    mov ecx, 1
    mov esi, OFFSET listaTemps
CicloMostrar:
    cmp ecx, totalLec
    ja GuardarArchivo

    push ecx
    push esi
    mov edx, OFFSET msgLectura
    mov ebx, lightGreen + (black * 16)
    call MostrarEstado
    pop esi
    pop ecx

    mov eax, ecx
    call WriteDec
    mov edx, OFFSET msgDosPuntos
    call WriteString
    mov edx, esi
    call WriteString
    mov edx, OFFSET msgGrados
    call WriteString

    mov eax, intervaloMs
    call Delay

    add esi, 16
    inc ecx
    jmp CicloMostrar

GuardarArchivo:
    mov esi, OFFSET bufRes
    mov ecx, 0
Contar:
    cmp BYTE PTR [esi + ecx], 0
    je Escribir
    inc ecx
    jmp Contar

Escribir:
    push ecx
    mov edx, OFFSET rutaRes
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je ErrorEscPop

    mov hArchivo, eax
    mov edx, OFFSET bufRes
    pop ecx
    push ecx
    call WriteToFile
    mov ebx, eax
    mov eax, hArchivo
    call CloseFile

    pop ecx
    cmp ebx, ecx
    jne ErrorEsc

    mov edx, OFFSET msgFin
    mov ebx, lightGreen + (black * 16)
    call MostrarEstado
    ret

ErrorEscPop:
    pop ecx
ErrorEsc:
    mov edx, OFFSET msgErrEsc
    mov ebx, lightRed + (black * 16)
    call MostrarEstado
    ret

ErrorCsv:
    mov edx, OFFSET msgErrCsv
    mov ebx, lightRed + (black * 16)
    call MostrarEstado
    ret
EjecutarSesion ENDP

END main
