; Proyecto Integrador Unidad 4 - Estacion de monitoreo (simulado con USB)
; Materia: Lenguajes de Interfaz (SCC-1014) - Unidad 4
; Alumnas: Natalia Lopez Ibarra y Frida Sofia Vega Vazquez
; Horario: 9:00 - 10:00 am y 8:00 - 9:00 am
; Docente: Dr. Jose Luis Medina Jimenez

INCLUDE Irvine32.inc

GetLogicalDrives PROTO STDCALL
ConstruirResultadosCSV PROTO STDCALL, bufferCsv:PTR BYTE, sitio:PTR BYTE, bufferOut:PTR BYTE

FILA_ESTADO     EQU 5
COL_ESTADO      EQU 2
ANCHO_LIMPIEZA  EQU 65

COLOR_ESPERA    EQU white + (black * 16)         ; Blanco brillante para que se vea nitido
COLOR_DETECTADA EQU lightCyan + (black * 16)
COLOR_LEYENDO   EQU white + (blue * 16)
COLOR_LECTURA   EQU lightGreen + (black * 16)
COLOR_FINAL     EQU lightGreen + (black * 16)
COLOR_ERROR     EQU lightRed + (black * 16)

.data
    tituloApp       BYTE "=== ESTACION DE MONITOREO USB - LENGUAJES DE INTERFAZ ===", 0
    msgEsperando    BYTE "Esperando memoria USB...", 0
    msgDetectada    BYTE "USB detectada: ", 0
    msgLeyendo      BYTE "Leyendo archivo...", 0
    msgLecturaPref  BYTE "Lectura ", 0
    msgDosPuntos    BYTE ": ", 0
    msgGradosC      BYTE " C", 0
    msgTerminado    BYTE "Proceso terminado. Puede retirar la USB.", 0
    msgErrCSV       BYTE "Error al abrir lecturas.csv", 0
    msgErrEscritura BYTE "Error al escribir resultados.csv", 0

    rutaIni         BYTE "?:\sensor.ini", 0
    rutaCsv         BYTE "?:\lecturas.csv", 0
    rutaRes         BYTE "?:\resultados.csv", 0

    mascaraBase     DWORD 0
    mascaraActual   DWORD 0
    unidadActiva    BYTE 0
    bitUnidadActiva DWORD 0

    nombreSitio     BYTE 64 DUP(0)
    intervaloMs     DWORD 2000

    archivoHandle   DWORD ?
    bytesLeidos     DWORD 0
    bufIni          BYTE 512 DUP(0)
    bufCsv          BYTE 4096 DUP(0)
    bufRes          BYTE 8192 DUP(0)

    tempActual      BYTE 32 DUP(0)
    contadorLectura DWORD 0

    tagSitio        BYTE "SITIO=", 0
    tagIntervalo    BYTE "INTERVALO_MS=", 0

.code
main PROC
    mov eax, COLOR_ESPERA
    call SetTextColor
    call Clrscr

    mov dh, 1
    mov dl, 2
    call Gotoxy
    mov edx, OFFSET tituloApp
    call WriteString

    INVOKE GetLogicalDrives
    mov mascaraBase, eax

CicloPrincipal:
    cmp unidadActiva, 0
    jne VerificarRetiroUSB

    mov edx, OFFSET msgEsperando
    mov ebx, COLOR_ESPERA
    call MostrarEstado

CicloDeteccion:
    INVOKE GetLogicalDrives
    mov mascaraActual, eax

    mov ebx, mascaraBase
    not ebx
    and eax, ebx
    cmp eax, 0
    je PausaEspera

    call BuscarUnidadConPerfil
    cmp al, 0
    je ActualizarBase

    mov unidadActiva, al
    mov rutaIni[0], al
    mov rutaCsv[0], al
    mov rutaRes[0], al
    call ProcesarSesionUSB
    jmp CicloPrincipal

ActualizarBase:
    mov eax, mascaraActual
    mov mascaraBase, eax

PausaEspera:
    mov eax, 400
    call Delay
    jmp CicloDeteccion

VerificarRetiroUSB:
    INVOKE GetLogicalDrives
    mov mascaraActual, eax
    test eax, bitUnidadActiva
    jnz SigueConectada

    mov unidadActiva, 0
    mov bitUnidadActiva, 0
    mov eax, mascaraActual
    mov mascaraBase, eax
    jmp CicloPrincipal

SigueConectada:
    mov eax, 400
    call Delay
    jmp VerificarRetiroUSB
main ENDP

LimpiarRenglon PROC
    push eax
    push ecx
    push edx
    mov eax, COLOR_ESPERA
    call SetTextColor
    mov dh, FILA_ESTADO
    mov dl, COL_ESTADO
    call Gotoxy
    mov ecx, ANCHO_LIMPIEZA
    mov al, ' '
L1:
    call WriteChar
    loop L1
    pop edx
    pop ecx
    pop eax
    ret
LimpiarRenglon ENDP

MostrarEstado PROC
    push eax
    push edx
    call LimpiarRenglon
    mov eax, ebx
    call SetTextColor
    mov dh, FILA_ESTADO
    mov dl, COL_ESTADO
    call Gotoxy
    pop edx
    call WriteString
    pop eax
    ret
MostrarEstado ENDP

BuscarUnidadConPerfil PROC
    push ebx
    push ecx
    push edx
    push esi
    mov ebx, eax
    mov ecx, 0
    mov esi, 1
B1:
    cmp ecx, 26
    jae BNo
    test ebx, esi
    jz BSig
    cmp ecx, 2
    jb BSig

    mov al, 'A'
    add al, cl
    mov rutaIni[0], al

    push ebx
    push ecx
    push esi
    mov edx, OFFSET rutaIni
    call OpenInputFile
    pop esi
    pop ecx
    pop ebx

    cmp eax, INVALID_HANDLE_VALUE
    je BSig

    push ebx
    push ecx
    push esi
    call CloseFile
    pop esi
    pop ecx
    pop ebx
    
    mov bitUnidadActiva, esi
    mov al, rutaIni[0]
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
BSig:
    shl esi, 1
    inc ecx
    jmp B1
BNo:
    mov al, 0
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
BuscarUnidadConPerfil ENDP

ProcesarSesionUSB PROC
    call LeerSensorIni
    cmp eax, 0
    je ErrOpen

    call LimpiarRenglon
    mov eax, COLOR_DETECTADA
    call SetTextColor
    mov dh, FILA_ESTADO
    mov dl, COL_ESTADO
    call Gotoxy
    mov edx, OFFSET msgDetectada
    call WriteString
    mov edx, OFFSET nombreSitio
    call WriteString
    mov eax, 1200
    call Delay

    mov edx, OFFSET msgLeyendo
    mov ebx, COLOR_LEYENDO
    call MostrarEstado
    mov eax, 1000
    call Delay

    mov edx, OFFSET rutaCsv
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je ErrOpen

    mov archivoHandle, eax
    mov edx, OFFSET bufCsv
    mov ecx, SIZEOF bufCsv - 1
    call ReadFromFile
    mov bytesLeidos, eax

    mov eax, archivoHandle
    call CloseFile

    mov eax, bytesLeidos
    cmp eax, 0
    je ErrOpen
    mov esi, OFFSET bufCsv
    add esi, eax
    mov BYTE PTR [esi], 0

    INVOKE ConstruirResultadosCSV, ADDR bufCsv, ADDR nombreSitio, ADDR bufRes
    cmp eax, 0
    je ErrOpen

    call MostrarLecturasEnConsola

    call GuardarResultadosEnUSB
    cmp eax, 0
    je ErrWrite

    mov edx, OFFSET msgTerminado
    mov ebx, COLOR_FINAL
    call MostrarEstado
    ret

ErrOpen:
    mov edx, OFFSET msgErrCSV
    mov ebx, COLOR_ERROR
    call MostrarEstado
    ret

ErrWrite:
    mov edx, OFFSET msgErrEscritura
    mov ebx, COLOR_ERROR
    call MostrarEstado
    ret
ProcesarSesionUSB ENDP

LeerSensorIni PROC
    mov edx, OFFSET rutaIni
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je FIni

    mov archivoHandle, eax
    mov edx, OFFSET bufIni
    mov ecx, SIZEOF bufIni - 1
    call ReadFromFile
    mov bytesLeidos, eax

    mov eax, archivoHandle
    call CloseFile

    mov eax, bytesLeidos
    cmp eax, 0
    je FIni
    mov esi, OFFSET bufIni
    add esi, eax
    mov BYTE PTR [esi], 0

    mov esi, OFFSET bufIni
    mov edi, OFFSET tagSitio
    call BuscarSubcadena
    cmp eax, 0
    je FIni

    mov esi, eax
    mov edi, OFFSET nombreSitio
    mov ecx, 60
CSit:
    mov al, [esi]
    cmp al, 0
    je FSit
    cmp al, 0Dh
    je FSit
    cmp al, 0Ah
    je FSit
    mov [edi], al
    inc esi
    inc edi
    loop CSit
FSit:
    mov BYTE PTR [edi], 0

    mov esi, OFFSET bufIni
    mov edi, OFFSET tagIntervalo
    call BuscarSubcadena
    cmp eax, 0
    je DefInt

    mov esi, eax
    call ConvertirTextoANum
    cmp eax, 0
    je DefInt
    mov intervaloMs, eax
    mov eax, 1
    ret
DefInt:
    mov intervaloMs, 2000
    mov eax, 1
    ret
FIni:
    mov eax, 0
    ret
LeerSensorIni ENDP

MostrarLecturasEnConsola PROC
    mov contadorLectura, 0
    mov esi, OFFSET bufCsv
SEnc:
    mov al, [esi]
    cmp al, 0
    je FMost
    inc esi
    cmp al, 0Ah
    jne SEnc
CMost:
    mov al, [esi]
    cmp al, 0
    je FMost
    cmp al, 0Dh
    je SVac
    cmp al, 0Ah
    je SVac
    cmp al, ' '
    je SVac
    jmp LVal
SVac:
    inc esi
    jmp CMost
LVal:
    mov edi, OFFSET tempActual
    mov ecx, 0
CVal:
    mov al, [esi]
    cmp al, 0
    je FVal
    cmp al, 0Dh
    je FVal
    cmp al, 0Ah
    je FVal
    cmp al, ' '
    je FVal
    mov [edi], al
    inc esi
    inc edi
    inc ecx
    jmp CVal
FVal:
    mov BYTE PTR [edi], 0
    cmp ecx, 0
    je CMost

    inc contadorLectura
    call LimpiarRenglon
    mov eax, COLOR_LECTURA
    call SetTextColor
    mov dh, FILA_ESTADO
    mov dl, COL_ESTADO
    call Gotoxy

    mov edx, OFFSET msgLecturaPref
    call WriteString
    mov eax, contadorLectura
    call WriteDec
    mov edx, OFFSET msgDosPuntos
    call WriteString
    mov edx, OFFSET tempActual
    call WriteString
    mov edx, OFFSET msgGradosC
    call WriteString

    mov eax, intervaloMs
    call Delay
    jmp CMost
FMost:
    ret
MostrarLecturasEnConsola ENDP

GuardarResultadosEnUSB PROC
    mov esi, OFFSET bufRes
    mov ecx, 0
CBytes:
    cmp BYTE PTR [esi], 0
    je LCont
    inc ecx
    inc esi
    jmp CBytes
LCont:
    cmp ecx, 0
    je EGuard
    push ecx

    mov edx, OFFSET rutaRes
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je ECrear

    mov archivoHandle, eax
    pop ecx
    push ecx

    mov eax, archivoHandle
    mov edx, OFFSET bufRes
    call WriteToFile
    mov ebx, eax

    mov eax, archivoHandle
    call CloseFile

    pop ecx
    cmp ebx, ecx
    jne EGuard

    mov eax, 1
    ret
ECrear:
    pop ecx
EGuard:
    mov eax, 0
    ret
GuardarResultadosEnUSB ENDP

BuscarSubcadena PROC
    push ebx
    push edx
    push esi
    push edi
CE1:
    cmp BYTE PTR [esi], 0
    je NH1
    mov ebx, esi
    mov edx, edi
CI1:
    mov al, [edx]
    cmp al, 0
    je H1
    cmp [ebx], al
    jne SE1
    inc ebx
    inc edx
    jmp CI1
SE1:
    inc esi
    jmp CE1
H1:
    mov eax, ebx
    pop edi
    pop esi
    pop edx
    pop ebx
    ret
NH1:
    mov eax, 0
    pop edi
    pop esi
    pop edx
    pop ebx
    ret
BuscarSubcadena ENDP

ConvertirTextoANum PROC
    push ebx
    push ecx
    push edx
    push esi
    mov eax, 0
    mov ebx, 10
CT1:
    mov cl, [esi]
    cmp cl, '0'
    jb FT1
    cmp cl, '9'
    ja FT1
    sub cl, '0'
    movzx edx, cl
    push edx
    mul ebx
    pop edx
    add eax, edx
    inc esi
    jmp CT1
FT1:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
ConvertirTextoANum ENDP

END main

