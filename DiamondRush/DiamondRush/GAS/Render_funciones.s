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
    add r2, r0, #OFF_PREVIO_BUF
    ldr r3, =0xFFFF @valor invalido para forzar el redraw
    mov r12, #0 @contador para iniciar
    mov r1, #TOTAL_CELLS    @cantidad de celdas 

fill_loop:
    @revisar si es el final
    cmp r12, r1
    bge fill_done

    @guardar el valor de r3 a la celda (cada celda contiene 2 bytes, preguntar a Tony si es necesario)
    strh r3, [r2, r12, lsl #1]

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
    mov r7, r2, @cap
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

.global render_diferencial
.type render_diferencial, %function
@r0 = puntero EstadoRender, cada final_buf y previo_buf = 2 bytes
@bits [7:0] son indice en tabla de glifos
@bits [15:0] = indice en tabla de colores
@cada entrada de las tablas son 8 bytes

render_diferencial:
    push{r4-r11, ;r}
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
    add r9, r4, #OFF_PREVIO_BUF

    mov r10, #0 @r10 = indice lineal
    mov r11, #TOTAL_CELLS

diff_loop:
    cmp r10, r11
    bge diff_done

    ldrh r0, [r8, r10, lsl #1] @celda actual
    ldrh r1, [r9, r10, lsl #1] @celda previa

    cmp r0, r1
    beq diff_next
    @Update el previo_buff con la celda nueva
    strh r0, [r9, r10, lsl#1]
    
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
    ldr r1, =tabla_glifos
    add r1, r1, r12, lsl #3
    ldr r3, [r1]
    ldr r0, [r1, #4]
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

.global render_panel_lateral
.type render_panel_lateral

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

    ldr r1, =table_colores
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
    add r8, r8 #1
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
    ldr r1, =table_colores
    add r1, r1, #(COLOR_RESET * 8)
    ldr r3, [r1]
    ldr r0, [r1, #4]
    dtr r0, [sp]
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
    mor r0, r5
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
    str r9, [sp]
    mov r0, r5
    mov r1, r6
    mov r2, r7
    bl anexar
    mov r6, r0

    ldr r3, =p_txt_puntos
    ldr r0, =p_txt_puntos_len
    ldr r0, [r0]
    str r9, [sp]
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
    ldr r1, =puntosGema
    ldr r1, [r1]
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
    ldr r1, =puntosEnemigo
    ldr r1, [r1]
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
    cmo r0, #'.'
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


