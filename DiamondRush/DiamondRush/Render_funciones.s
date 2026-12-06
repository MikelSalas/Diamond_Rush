.syntax unified
.include "Render_equ.inc"
.text

.global render_init
.type render_init, %function
@se pasan los siguientes argumentos a esta funcion (casi todos son punteros)
@r0=st (EstadoRender*), r1=mapa, r2=entidades, r3=glifosPared, [sp]=salida, [sp,#4]=capSalida
render_init:    @funcion de inicializacion
    push {r4-r6, lr}

    @guarda los punteros (mapa, entidades, glifos)
    str r1, [r0, #OFF_MAPA] 
    str r2, [r0, #OFF_ENTIDADES]
    str r3, [r0, #OFF_GLIFOS_PARED] 

    @sacar argumentos del stack
    @al pasar argumentos solo se pasan r0-r3, el resto va en el stack
    ldr r4, [sp, #16]   @saca el buffer de salida
    ldr r5, [sp, #20]   @saca la capacidad maxima

    @inicializar el buffer de salida (para la escritura hecha en renderDiferential)
    str r4, [r0, #OFF_SALIDA]
    mov r6, #0  @longitud al inicio = 0
    str r6, [r0, #OFF_LEN_SALIDA]
    str r5, [r0, #OFF_CAP_SALIDA]

    @inicializa las puertas y el estado del jugador
    @se guarda un 0 en cada uno
    strb r6, [r0, #OFF_PUERTA1]
    strb r6, [r0, #OFF_PUERTA2]
    strb r6, [r0, #OFF_PUERTA3]
    strb r6, [r0, #OFF_JUGADOR_HERIDO]

    @guarda como verdadero que el panel está pendiente para ser dibujado
    mov r6, #1
    strb r6, [r0, #OFF_PANEL_PENDIENTE]

    @llama a ser dibujado (primera vez ya que es inicializacion)
    bl render_force_full_redraw

    @retorna 
    pop {r4-r6, lr}
    bx lr

.global render_set_jugador_herido
.type render_set_jugador_herido, %function
@recibe como paremetro:
@r0 = st (EstadoRender*), r1=herido (si está herido o no)
render_set_jugador_herido:  @hace el renderizado de si un jugador estuvo herido
    @compara si está herido
    cmp r1, #0
    @si r1=0 se queda como 0, de caso contrario se vuelve 1 (para normalizar)
    movne r1, #1  
    strb r1, [r0, #OFF_JUGADOR_HERIDO]
    bx lr

.global render_set_puerta_abierta
.type render_set_puerta_abierta, %function
@recibe como parametro:
@r0 = st (EstadoRender*, r1=indice de puerta (0,1,2), r2=abierta o no (0 o 1))
render_set_puerta_abierta: @cambia estado de una puerta
    @revisar si es puerta 0,1,2
    cmp r1, #0
    beq puerta1

    cmp r1, #1
    beq puerta2

    cmp r1, #2
    beq puerta3

    @no hace nada si no es
    bx lr 

@modificar r3 para guardar el offset de la puerta correcta
puerta1:
    mov r3, #OFF_PUERTA1
    b set_puerta

puerta2:
    mov r3, #OFF_PUERTA2
    b set_puerta

puerta3:
    mov r3, #OFF_PUERTA3
    b set_puerta

set_puerta:
    @normalizar, si es 0 mantener, si es algo diferente -> 1
    cmp r2, #0
    movne r2, #1

    @guardar el estado de la puerta usando el offset guardado r3
    strb r2, [r0, r3]

    bx lr

.global render_force_full_redraw
.type render_force_full_redraw, %function
@solo recibe r0 = st (estadoRender*)
render_force_full_redraw: @funcion para dibujar todo nuevamente
    @poner el flag de panel pendiente a 1
    mov r1, #1
    strb r1, [r0, #OFF_PANEL_PENDIENTE]
    
    @encontrar el inicio de previoBuf
    movw r2, #OFF_PREVIO_BUF
    add r2, r0, r2
    ldr r3, =0xFFFF @valor invalido para forzar el redraw
    mov r12, #0 @contador para iniciar
    mov r1, #TOTAL_CELLS    @cantidad de celdas 

fill_loop:
    @revisar si es el final
    cmp r12, r1
    bge fill_done

    @guardar el valor de r3 a la celda (cada celda contiene 2 bytes, preguntar a Tony si es necesario)
    add r0, r2, r12, lsl #1                 @r0 = dirección de previoBuf[r12] (r2 + r12*2)
    strh r3, [r0]                           @Escribe el valor inválido en esa celda

    @inc a r12 y repetir
    add r12, r12, #1
    b fill_loop

fill_done:
    @retorna
    bx lr

.global anexar
.type anexar, %function
@recibe los siguientes parametros:
@r0 = dst, r1=len, r2=cap, r3=src, [sp]=srcLen, retorna nuevo len en r0
anexar: @basicamente para concatenar strings
    push {r4-r6}
    
    @sacar el valor de srcLen del stack
    ldr r4, [sp, #12] 

    @si el texto que vamos a agregar tiene longitud 0 -> retornar
    cmp r4, #0
    beq anexar_done

    @revisar si la longitud actual ya sobrepasa el maximo
    cmp r1, r2
    bhs anexar_done

    @sumar ambas longitudes y revisar si cabe 
    add r5, r1, r4
    cmp r5, r2
    bls anexar_loop
    @de lo contrario reemplazar srcLen con el tamaño que queda
    sub r4, r2, r1

anexar_loop:
    @revisar si ya agregamos lo indicado
    cmp r4, #0
    bls anexar_done
    ldrb r6, [r3], #1 @guarda el primer caracter
    strb r6, [r0, r1] @escribe el caracter a dst en el indice 
    add r1, r1, #1 @inc al indice/len
    sub r4, r4, #1 @dec al contador/srcLen
    b anexar_loop

anexar_done:
    mov r0, r1
    pop {r4-r6}
    bx lr

.global numeroATexto
.type numeroATexto, %function
@r0=dst, r1=numero, se retorna la cantidad de bytes escritos en r0
numeroATexto: @funcion de numero a texto (unsigned 32 bit ints)
    push {r4-r6}
    sub sp, sp, #12 @reservar 12 bytes de memoria en el stack

    mov r2, #0  @cantidad de digitos extraidos (indice tambien)
    mov r3, #10 @base 10

    @revisar que no sea caso especial (numero = 0)
    cmp r1, #0 
    bne itoa_loop

    @en caso de ser 0
    mov r4, #'0'
    strb r4, [r0]
    mov r0, #1  @1 digito
    b itoa_done

itoa_loop:
    udiv r4, r1, r3 @num/10 guardado en r4
    mls r5, r4, r3, r1  @sacar el digito (modulo basicamnete)

    add r5, r5, #'0'  @convertir a su valor en ascii

    strb r5, [sp, r2]  @guarda el digito en el stack

    add r2, r2, #1  @inc contador/indice
    mov r1, r4  @reemplazar valor original a r4

    @condicion de finalizacion
    cmp r1, #0
    bne itoa_loop

    @contador para cantidad de digitos escritos (tambien para indice)
    mov r6, #0

itoa_reverse:
    @restar para encontrar el indice de lectura, comparar para terminar
    subs r2, r2, #1     @subs hace la resta y actualiza banderas
    bmi itoa_return

    ldrb r4, [sp, r2]   @saca el digito en ascii del stack
    strb r4, [r0, r6]   @escribe el ascii a r0 en la posicion/indice de r6

    add r6, r6, #1 @inc al indice/contador
    b itoa_reverse

itoa_return:
    mov r0, r6

itoa_done:
    add sp, sp, #12 @restaurar la posicion del stack
    pop {r4-r6}
    bx lr

.global irA
.type irA, %function
@r0=dst, r1=len, r2=cap, r3=fila, [sp]=col, retorna nuevo len en r0
irA: @funcion MUY IMPORTANTE, Construye el codigo ansi 
    push {r4-r10, lr}
    sub sp, sp, #24 @espacio en el stack para guardar el numero de la fila y la columna
    
    @guarda los valores
    ldr r4, [sp, #56] @saca el valor de col del stack
    mov r5, r0  @dst
    mov r6, r1  @len
    mov r7, r2 @cap
    mov r8, r3  @row

    @llamada para hacer append "\x1b[" (inicio del codigo ansi)
    adr r9, esc_prefix @encuentra la direccion del texto y lo pone en r9
    sub sp, sp, #8  @reservar espacio en el stack para el quinto argumento
    mov r0, #2  @"\x1b[" solo toma 2 bytes (srcLen)
    str r0, [sp] @cargar srcLen al espacio del stack
    mov r0, r5 @cargar dst
    mov r1, r6 @cargar len
    mov r2, r7 @cargar cap
    mov r3, r9 @cargar la direccion de la palabra
    bl anexar
    add sp, sp, #8 @restablecer
    mov r6, r0 @len = nuevoLen (anexar lo retorna en r0)

    @formateo de row para agregar al codigo ansi
    add r0, sp, #0 @pone la direccion del tempBuf para la fila en ascii
    mov r1, r8  @r1=row
    bl numeroATexto
    sub sp, sp, #8
    str r0, [sp]    @r0 contiene cantidad de caracteres 
    mov r0, r5
    mov r1, r6
    mov r2, r7
    add r3, sp, #8  @el numero convertido se encuentra en el tempBuf
    bl anexar
    add sp, sp, #8
    mov r6, r0

    @se hace append ";", mismo proceso que en "\x1b["
    adr r9, semi_char
    sub sp, sp, #8
    mov r0, #1
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    mov r3, r9
    bl anexar
    add sp, sp, #8
    mov r6, r0

    @formateo de col para el codigo ansi
    add r0, sp, #12 @direccion de tempbuf para col en ascii
    mov r1, r4 @r1=col
    bl numeroATexto
    sub sp, sp, #8
    str r0, [sp]    @r0 = cantidad de caracteres de col
    mov r0, r5
    mov r1, r6
    mov r2, r7
    add r3, sp, #20 @direccion de tempbuf donde se encuentra col en ascii
    bl anexar
    add sp, sp, #8
    mov r6, r0

    @append de "H", final del codigo
    adr r9, end_h_char
    sub sp, sp, #8
    mov r0, #1
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    mov r3, r9
    bl anexar
    add sp, sp, #8
    
    add sp, sp, #24
    pop {r4-r10, lr}
    bx lr

.balign 4
esc_prefix: .ascii "\x1b["
semi_char: .ascii ";"
end_h_char: .ascii "H"
.balign 4

@aqui axel
.global combinar_buffer              @Exporta el símbolo combinar_buffer para enlazarlo con C++
.type combinar_buffer, %function       @Marca combinar_buffer como función ejecutable en ELF/GAS
@r0 = st (EstadoRender*)            @Recibe en r0 el puntero a la estructura EstadoRender
combinar_buffer:                      @Etiqueta de inicio de la rutina
    push {r4-r11, lr}            @Guarda en pila r4..r11 (callee-saved) y lr (dirección de retorno)

    @--- PARTE 1: HUD (80 celdas -> filas 0 y 1 de finalBuf) ---
    add r4, r0, #OFF_HUD             @r4 = dirección base de st->hud[0][0] (offset 24)
    add r5, r0, #OFF_FINAL_BUF       @r5 = dirección base de st->finalBuf[0][0] (offset 104)
    mov r6, #0                  @r6 = índice i = 0 (recorre las celdas del HUD)
    mov r7, #80             @r7 = límite 80 celdas (2 filas * 40 columnas)

hud_loop:                     @Inicio del bucle para las 80 celdas del HUD
    cmp r6, r7            @Compara el índice actual i con 80
    bge hud_done               @Si i >= 80, termina el procesamiento del HUD y salta a hud_done

    ldrb r8, [r4, r6]      @Lee el byte ch en hud[i] (r4 + r6)

    cmp r8, #0               @Comprueba si la celda del HUD está en 0 (sin inicializar)
    moveq r8, #32         @Si ch == 0, lo convierte en espacio ASCII (32 = ' ')

    cmp r8, #1           @Comprueba si ch == 1 (código de corazón lleno en HUD)
    bne check_corazon_perdido       @Si no es 1, pasa a revisar si es corazón perdido
    mov r1, #GLYPH_HEART          @Asigna glifo de corazón (índice de tabla_glifos)
    mov r2, #COLOR_RED        @Asigna color rojo para corazón lleno
    b pack_hud               @Salta a empaquetar glifo y color en uint16_t

check_corazon_perdido:            @Comprueba si la celda representa un corazón perdido
    cmp r8, #126         @Compara ch con '~' (126), marcador de vida perdida
    bne hud_ascii               @Si no es '~', se trata como carácter ASCII normal
    mov r1, #GLYPH_HEART           @Usa el mismo glifo de corazón para corazón perdido
    mov r2, #COLOR_HEART_LOST         @Usa el color gris oscuro definido para corazón perdido
    b pack_hud          @Salta a empaquetar glifo y color en uint16_t

hud_ascii:                @Caso general: carácter ASCII normal del HUD
    mov r1, r8                @El byte bajo/glifo es el propio código ASCII en r8
    mov r2, #COLOR_RESET             @Usa color por defecto / reset (0)

pack_hud:             @Empaqueta glifo (r1) y color (r2) en un valor de 16 bits
    orr r3, r1, r2, lsl #8               @r3 = (color << 8) | glifo (color en byte alto, glifo en bajo)
    add r12, r5, r6, lsl #1             @r12 = dirección de finalBuf[i] (r5 + i*2), strh no admite lsl
    strh r3, [r12]                  @Escribe el halfword (2 bytes) en finalBuf[i]

    add r6, r6, #1               @Incrementa el índice del HUD: i++
    b hud_loop                @Repite el bucle del HUD

hud_done:               @Fin del bucle del HUD; comienza el bucle del mapa
    @PARTE 2: MAPA + ENTIDADES (800 celdas -> filas 2..21 de finalBuf)
    ldr r4, [r0, #OFF_MAPA]       @Carga en r4 el puntero st->mapa (offset 0)
    ldr r5, [r0, #OFF_ENTIDADES]        @Carga en r5 el puntero st->entidades (offset 4)
    ldr r6, [r0, #OFF_GLIFOS_PARED]         @Carga en r6 el puntero st->glifosPared (offset 8)
    add r7, r0, #OFF_FINAL_BUF          @r7 = dirección base de st->finalBuf[0][0]
    add r7, r7, #160         @Avanza 160 bytes (80 celdas * 2 bytes) -> finalBuf[2][0]

    ldrb r9, [r0, #OFF_JUGADOR_HERIDO]     @Carga en r9 el flag jugadorHerido (offset 3627)
    ldr r10, =tabla_combinar_celdas      @Carga en r10 la dirección base de tabla_combinar_celdas

    mov r8, #0              @r8 = índice lineal idx = 0 (0..799)
    mov r11, #800           @r11 = total de celdas del mapa (20 filas * 40 cols = 800)

map_loop:                   @Inicio del bucle para las 800 celdas del mapa
    cmp r8, r11                @Compara idx con 800
    bge map_done              @Si idx >= 800, termina el recorrido del mapa

    ldrb r1, [r5, r8]          @Lee entidades[idx] en r1
    cmp r1, #CELL_EMPTY           @Comprueba si hay entidad (distinta de CELL_EMPTY = 0)
    ldrbeq r1, [r4, r8]       @Si entidades[idx] es vacío, toma mapa[idx] como celda activa

    @Limitar por seguridad si el valor excede CELL_HEART (18)
    cmp r1, #CELL_HEART        @Compara el tipo de celda con el máximo enum válido (18)
    movhi r1, #CELL_EMPTY      @Si es mayor (inválido/corrupto), lo fuerza a CELL_EMPTY

    @Cada entrada de tabla_combinar_celdas ocupa 2 bytes: [glifo, color]
    add r12, r10, r1, lsl #1           @r12 = &tabla_combinar_celdas[tipo * 2]
    ldrb r2, [r12]              @r2 = glifo por defecto desde la tabla (byte 0)
    ldrb r3, [r12, #1]           @r3 = color por defecto desde la tabla (byte 1)

    @Caso especial 1: pared usa su glifo individual en glifosPared[idx]
    cmp r1, #CELL_WALL        @Comprueba si la celda combinada es una pared
    ldrbeq r2, [r6, r8]          @Si es pared, reemplaza el glifo por glifosPared[idx]
    @moho: el byte trae el glifo en los bits 0-4 y la variante de color en los bits 5-6
    lsreq r3, r2, #5             @r3 = variante (0 cafe, 1 moho pantano, 2 moho claro)
    andeq r2, r2, #0x1F          @r2 = indice del glifo
    addeq r3, r3, #COLOR_WALL_MAIN   @COLOR_WALL_MAIN, ALT1 y ALT2 son consecutivos (1, 2, 3)

    @puertas (CELL_DOOR..CELL_DOOR_B = 12..14); si su color esta abierto cambia el glifo
    sub r12, r1, #CELL_DOOR
    cmp r12, #2
    bhi no_es_puerta             @sin signo: cualquier tipo que no sea 12..14 salta
    add r12, r0, r12             @r12 = st + indice de la puerta
    ldrb r12, [r12, #OFF_PUERTA1]    @r12 = st->puertasAbiertas[indice]
    cmp r12, #0
    movne r2, #GLYPH_DOOR_OPEN
    b write_map_cell
no_es_puerta:

    @Caso especial 2: jugador herido cambia de color
    cmp r1, #CELL_PLAYER         @Comprueba si la celda combinada es el jugador
    bne write_map_cell           @Si no es el jugador, pasa directo a escribir la celda
    cmp r9, #0                 @Comprueba si jugadorHerido != 0
    movne r3, #COLOR_PLAYER_HURT    @Si está herido, cambia el color a COLOR_PLAYER_HURT

write_map_cell:            @Empaqueta y escribe la celda resultante en finalBuf[2+r][c]
    orr r12, r2, r3, lsl #8         @r12 = (color << 8) | glifo (uint16_t)
    add r1, r7, r8, lsl #1        @r1 = dirección de finalBuf[2+r][c] (r7 + idx*2), strh no admite lsl
    strh r12, [r1]             @Guarda los 2 bytes en finalBuf[2 + r][c]

    add r8, r8, #1        @Incrementa el índice lineal del mapa: idx++
    b map_loop                @Repite el bucle del mapa

map_done:                   @Fin de combinar_buffer
    pop {r4-r11, lr}         @Restaura registros preservados y la dirección de retorno lr
    bx lr           @Regresa al llamador en C++

.ltorg                  @Pool de literales aquí, cerca del ldr r10, =tabla_combinar_celdas

@Tabla de 19 entradas (CellType 0..18): byte 0 = glifo, byte 1 = color
.balign 4                      @Alinea a 4 bytes antes de colocar datos
tabla_combinar_celdas:                     @Tabla de consulta rápida indexada por CellType (0..17)
    .byte GLYPH_SPACE,   COLOR_RESET        @Entrada 0: CELL_EMPTY -> espacio, sin color especial
    .byte GLYPH_WALL_H,  COLOR_WALL_MAIN    @Entrada 1: CELL_WALL -> glifo base pared, color de pared
    .byte GLYPH_DIAMOND, COLOR_DIAMOND      @Entrada 2: CELL_DIAMOND -> glifo diamante, color diamante
    .byte GLYPH_ROCK,    COLOR_ROCK         @Entrada 3: CELL_ROCK -> glifo roca, color roca
    .byte GLYPH_PLAYER,  COLOR_PLAYER_OK    @Entrada 4: CELL_PLAYER -> glifo jugador, color normal
    .byte GLYPH_EXIT,    COLOR_EXIT         @Entrada 5: CELL_EXIT -> glifo salida, color salida
    .byte GLYPH_ENEMY,   COLOR_ENEMY_H      @Entrada 6: CELL_ENEMY -> glifo enemigo, color verde
    .byte GLYPH_ENEMY,   COLOR_ENEMY_H      @Entrada 7: CELL_ENEMY_H -> glifo enemigo, color verde
    .byte GLYPH_ENEMY,   COLOR_ENEMY_V      @Entrada 8: CELL_ENEMY_V -> glifo enemigo, color rojo
    .byte GLYPH_BUTTON,  COLOR_RED          @Entrada 9: CELL_BUTTON -> glifo botón, color rojo
    .byte GLYPH_BUTTON,  COLOR_GREEN        @Entrada 10: CELL_BUTTON_G -> glifo botón, color verde
    .byte GLYPH_BUTTON,  COLOR_BLUE         @Entrada 11: CELL_BUTTON_B -> glifo botón, color azul
    .byte GLYPH_DOOR,    COLOR_RED          @Entrada 12: CELL_DOOR -> glifo puerta, color rojo
    .byte GLYPH_DOOR,    COLOR_GREEN        @Entrada 13: CELL_DOOR_G -> glifo puerta, color verde
    .byte GLYPH_DOOR,    COLOR_BLUE         @Entrada 14: CELL_DOOR_B -> glifo puerta, color azul
    .byte GLYPH_BUSH,    COLOR_BUSH         @Entrada 15: CELL_BUSH -> glifo arbusto, color arbusto
    .byte GLYPH_WHIP_H,  COLOR_WHIP         @Entrada 16: CELL_WHIP_H -> glifo látigo horizontal, color látigo
    .byte GLYPH_WHIP_V,  COLOR_WHIP         @Entrada 17: CELL_WHIP_V -> glifo látigo vertical, color látigo
    .byte GLYPH_HEART,   COLOR_RED          @Entrada 18: CELL_HEART -> glifo corazón, color rojo
.balign 4                                   @Deja el final alineado a 4 bytes

.global render_diferencial
.type render_diferencial, %function
@r0 = puntero EstadoRender, cada final_buf y previo_buf = 2 bytes
@bits [7:0] son indice en tabla de glifos
@bits [15:0] = indice en tabla de colores
@cada entrada de las tablas son 8 bytes

render_diferencial:
    push {r4-r11, lr}               @guarda registros y direccion de retorno
    sub sp, sp, #16                 @[sp] = arg5, [sp, #4] = glyph_index
                                    @[sp, #8] = color_indx
    mov r4, r0 @r4 = st, r5 = dst, r6 = len actual, r7 = cap
    ldr r5, [r4, #OFF_SALIDA]
    ldr r6, [r4, #OFF_LEN_SALIDA]
    ldr r7, [r4, #OFF_CAP_SALIDA]

    @El panel lateral si esta pendiente
    ldrb r0, [r4, #OFF_PANEL_PENDIENTE]
    cmp r0, #0
    beq panel_listo

    @sincronizar len en st antes de llamar a la rutina del panel y luego recuperar el nuevo len
    str r6, [r4, #OFF_LEN_SALIDA]
    mov r0, r4
    bl render_panel_lateral
    ldr r6, [r4, #OFF_LEN_SALIDA]

    mov r0, #0
    strb r0, [r4, #OFF_PANEL_PENDIENTE]

panel_listo:
    add r8, r4, #OFF_FINAL_BUF
    movw r9, #OFF_PREVIO_BUF
    add r9, r4, r9

    mov r10, #0 @r10 = indice lineal
    mov r11, #TOTAL_CELLS

diff_loop:
    cmp r10, r11
    bge diff_done

    add r12, r8, r10, lsl #1        @r12 = direccion de finalBuf[idx], ldrh no admite lsl
    ldrh r0, [r12] @celda actual
    add r12, r9, r10, lsl #1        @r12 = direccion de previoBuf[idx]
    ldrh r1, [r12] @celda previa

    cmp r0, r1
    beq diff_next
    @Update el previo_buff con la celda nueva
    strh r0, [r12]                  @guarda la celda nueva en previoBuf
    
    @separa glyph_ind y color_ind en el marco local
    and r2, r0, #0xFF
    lsr r3, r0, #8
    and r3, r3, #0xFF
    str r2, [sp, #4]
    str r3, [sp, #8]

    @fila_ansi = (idx / MAP_WIDTH) + 1 + Margen_sup
    @col_ansi = (idx % Map_width) + 1 + margen_izq
    mov r0, #MAP_WIDTH
    udiv r1, r10, r0 @r1 = fila
    mls r2, r1, r0, r10 @r2 = col

    add r3, r1, #(1+ MARGEN_SUP) @r3 = fila ANSI, r0 = colANSI, [sp] = 5.o arg de irA
    add r0, r2, #(1 + MARGEN_IZQ)
    str r0, [sp]

    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl irA
    mov r6, r0 @len post irA

    @ 2) anexar color de la celda, con tabla_colores + color_ind*8
    ldr r12, [sp, #8]
    ldr r1, =tabla_colores
    add r1, r1, r12, lsl #3
    ldr r3, [r1] @src = ptr color
    ldr r0, [r1, #4] @srcLen = len color
    str r0, [sp]

    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @3) Anexar el glifo: tabla_glifos + glyph_idx*8

    ldr r12, [sp, #4]
    cmp r12, #32                    @indices menores a 32 salen de tabla_glifos
    bhs glifo_ascii                 @de 32 en adelante es un caracter ASCII del HUD
    ldr r1, =tabla_glifos
    add r1, r1, r12, lsl #3
    ldr r3, [r1]
    ldr r0, [r1, #4]
    b glifo_anexar                  @salta a anexar el glifo de la tabla
glifo_ascii:
    strb r12, [sp, #12]             @guarda el caracter en el espacio libre del marco
    add r3, sp, #12                 @src = direccion del caracter
    mov r0, #1                      @srcLen = 1
glifo_anexar:
    str r0, [sp]

    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0 @len tras glifo

    @4) anexar COLOR_RESET: tabla_colores + color_reset*8
    ldr r1, =tabla_colores
    add r1, r1, #(COLOR_RESET*8)
    ldr r3, [r1]    @src = ptr reset
    ldr r0, [r1, #4]    @srcLen = len reset
    str r0, [sp]

    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0 @len tras reset

diff_next:
    add r10, r10, #1
    b diff_loop

diff_done:
    str r6, [r4, #OFF_LEN_SALIDA]
    add sp, sp, #16
    pop {r4-r11, lr}
    bx lr

.equ PANEL_COL, (MARGEN_IZQ + MAP_WIDTH + 4)
.equ SPRITE_W, 9
.equ SPRITE_H, 14
.equ PUNTOS_GEMA, 10                @puntos por gema, igual que puntosGema en Constantes.h
.equ PUNTOS_ENEMIGO, 30             @puntos por eliminar enemigo

.global render_panel_lateral
.type render_panel_lateral, %function

render_panel_lateral:
    push {r4-r11, lr}
    sub sp, sp, #16 @[sp] = arg5 para irA/anexaar, [sp, #4-#12] = locales

    mov r4, r0  @r4 = st, r5 = dst, r6 = len, r7 = cap
    ldr r5, [r4, #OFF_SALIDA]
    ldr r6, [r4, #OFF_LEN_SALIDA]
    ldr r7, [r4, #OFF_CAP_SALIDA]

    @fila logica f = 1
    mov r8, #1 @r8  = fila logica actual (f)

    @Titulo de controles
    add r3, r8, #MARGEN_SUP
    add r8, r8, #1
    mov r0, #PANEL_COL
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl irA
    mov r6, r0

    ldr r3, =p_col_titulo
    ldr r0, =p_col_titulo_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r3, =p_txt_controles
    ldr r0, =p_txt_controles_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r1, =tabla_colores          @nombre corregido de la tabla de colores
    add r1, r1, #(COLOR_RESET * 8)
    ldr r3, [r1]
    ldr r0, [r1, #4]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @lineas de controles
    ldr r9, =lista_controles
    mov r10, #0

bucle_controles:
    cmp r10, #5
    bge fin_controles

    add r3, r8, #MARGEN_SUP
    add r8, r8, #1                  @faltaba la coma
    mov r0, #PANEL_COL
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl irA
    mov r6, r0

    @color tecla
    ldr r3, =p_col_tecla
    ldr r0, =p_col_tecla_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @texto tecla
    ldr r3, [r9, #0]
    ldr r0, [r9, #4]
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @reset ANSI
    ldr r1, =tabla_colores          @nombre corregido de la tabla de colores
    add r1, r1, #(COLOR_RESET * 8)
    ldr r3, [r1]
    ldr r0, [r1, #4]
    str r0, [sp]                    @era dtr
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @texto descriptivo
    ldr r3, [r9, #8]
    ldr r0, [r9, #12]
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5                      @era mor
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    add r9, r9, #16
    add r10, r10, #1
    b bucle_controles


fin_controles:
    add r8, r8, #1

    add r3, r8, #MARGEN_SUP
    add r8, r8, #1
    mov r0, #PANEL_COL
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl irA
    mov r6, r0

    ldr r3, =p_col_titulo
    ldr r0, =p_col_titulo_len
    ldr r0, [r0]
    str r0, [sp]                    @el largo va en r0, no en r9
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r3, =p_txt_puntos
    ldr r0, =p_txt_puntos_len
    ldr r0, [r0]
    str r0, [sp]                    @el largo va en r0, no en r9
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r1, =tabla_colores
    add r1, r1, #(COLOR_RESET * 8)
    ldr r3, [r1]
    ldr r0, [r1, #4]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @linea de puntos
    add r3, r8, #MARGEN_SUP
    add r8, r8, #1
    mov r0, #PANEL_COL
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl irA
    mov r6, r0

    ldr r3, =p_col_gema
    ldr r0, =p_col_gema_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r3, =p_sym_gema
    ldr r0, =p_sym_gema_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r1, =tabla_colores
    add r1, r1, #(COLOR_RESET * 8)
    ldr r3, [r1]
    ldr r0, [r1, #4]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r3, =p_txt_eq_mas
    ldr r0, =p_txt_eq_mas_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    add r0, sp, #4
    mov r1, #PUNTOS_GEMA            @valor por constante, puntosGema de C++ no se enlaza
    bl numeroATexto
    str r0, [sp]
    add r3, sp, #4
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r3, =p_txt_pts_suf
    ldr r0, =p_txt_pts_suf_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @linea 2
    add r3, r8, #MARGEN_SUP
    add r8, r8, #1
    mov r0, #PANEL_COL
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl irA
    mov r6, r0

    ldr r3, =p_txt_elim_ene
    ldr r0, =p_txt_elim_ene_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    add r0, sp, #4
    mov r1, #PUNTOS_ENEMIGO         @valor por constante, puntosEnemigo no existia
    bl numeroATexto
    str r0, [sp]
    add r3, sp, #4
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r3, =p_txt_pts_suf
    ldr r0, =p_txt_pts_suf_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @linea 3
    add r3, r8, #MARGEN_SUP
    add r8, r8, #1
    mov r0, #PANEL_COL
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl irA
    mov r6, r0

    ldr r3, =p_txt_tiempo_pts
    ldr r0, =p_txt_tiempo_pts_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0
    add r8, r8, #1

    mov r9, #0 @fila del spirte
sprite_fila_loop:
    cmp r9, #SPRITE_H
    bge fin_panel

    add r3, r8, r9
    add r3, r3, #MARGEN_SUP
    mov r0, #PANEL_COL
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl irA
    mov r6, r0

    @Sangria
    ldr r3, =p_sangria
    ldr r0, =p_sangria_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r11, =sprite_explorador
    add r11, r11, r9, lsl #3
    ldr r11, [r11]
    mov r10, #0

spirte_col_loop:
    cmp r10, #SPRITE_W
    bge sprite_col_done

    ldrb r0, [r11, r10]
    cmp r0, #'.'                    @era cmo
    beq pixel_vacio

    ldr r1, =mapa_colores_sprite
buscar_color_loop:
    ldrb r2, [r1]
    cmp r2, #0
    beq pixel_siguiente
    cmp r2, r0
    beq color_encontrado
    add r1, r1, #12
    b buscar_color_loop
    
color_encontrado:  
    ldr r3, [r1, #4]
    ldr r0, [r1, #8]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @anexar los cuadritos
    ldr r3, =p_bloque_doble
    ldr r0, =p_bloque_doble_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    @reset ANSI
    ldr r1, =tabla_colores
    add r1, r1, #(COLOR_RESET * 8)
    ldr r3, [r1]
    ldr r0, [r1, #4]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0
    b pixel_siguiente

pixel_vacio:
    ldr r3, =p_dos_espacios
    ldr r0, =p_dos_espacios_len
    ldr r0, [r0]
    str r0, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

pixel_siguiente:
    add r10, r10, #1
    b spirte_col_loop

sprite_col_done:
    add r9, r9, #1
    b sprite_fila_loop

fin_panel:
    str r6, [r4, #OFF_LEN_SALIDA]
    add sp, sp, #16
    pop {r4-r11, lr}
    bx lr

.ltorg                              