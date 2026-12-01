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