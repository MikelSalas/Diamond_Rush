.syntax unified
.include "Render_equ.inc"
.text

@definicion de las tablas como ".global" para poder acceder en otras clases
.global tabla_glifos
.global tabla_colores

@tabla de glifos, se guarda la direccion del ascii y luego la longitud
tabla_glifos:
    .word s_space, s_space_len
    .word s_diamond, s_diamond_len
    .word s_rock, s_rock_len
    .word s_player, s_player_len
    .word s_exit, s_exit_len
    .word s_enemy, s_enemy_len
    .word s_button, s_button_len
    .word s_door, s_door_len
    .word s_bush, s_bush_len
    .word s_whip_h, s_whip_h_len
    .word s_whip_v, s_whip_v_len
    .word s_heart, s_heart_len
    .word s_wall_h, s_wall_h_len
    .word s_wall_v, s_wall_v_len
    .word s_wall_tl, s_wall_tl_len
    .word s_wall_tr, s_wall_tr_len
    .word s_wall_bl, s_wall_bl_len
    .word s_wall_br, s_wall_br_len
    .word s_wall_tj, s_wall_tj_len
    .word s_wall_bj, s_wall_bj_len
    .word s_wall_lj, s_wall_lj_len
    .word s_wall_rj, s_wall_rj_len
    .word s_wall_xj, s_wall_xj_len
    .word s_wall_shade, s_wall_shade_len
    .word s_wall_hash, s_wall_hash_len
    .word s_door_open, s_door_open_len

@tabla de colores y codigos ansii, guardando uno a la par de la direccion
tabla_colores:
    .word c_reset, c_reset_len
    .word c_wall_main, c_wall_main_len
    .word c_wall_alt1, c_wall_alt1_len
    .word c_wall_alt2, c_wall_alt2_len
    .word c_diamond, c_diamond_len
    .word c_rock, c_rock_len
    .word c_player_ok, c_player_ok_len
    .word c_player_hurt, c_player_hurt_len
    .word c_exit, c_exit_len
    .word c_enemy_h, c_enemy_h_len
    .word c_enemy_v, c_enemy_v_len
    .word c_red, c_red_len
    .word c_green, c_green_len
    .word c_blue, c_blue_len
    .word c_bush, c_bush_len
    .word c_whip, c_whip_len
    .word c_heart_lost, c_heart_lost_len

@definicion de los simbolos/caracteres ascii y sus longitudes
s_space: .ascii " "
s_space_len = . - s_space

s_diamond: .ascii "♦"
s_diamond_len = . - s_diamond

s_rock: .ascii "●"
s_rock_len = . - s_rock

s_player: .ascii "☺"
s_player_len = . - s_player

s_exit: .ascii "∏"
s_exit_len = . - s_exit

s_enemy: .ascii "§"
s_enemy_len = . - s_enemy

s_button: .ascii "o"
s_button_len = . - s_button

s_door: .ascii "▓"
s_door_len = . - s_door

s_door_open: .ascii "░"
s_door_open_len = . - s_door_open

s_bush: .ascii "₪"
s_bush_len = . - s_bush

s_whip_h: .ascii "─"
s_whip_h_len = . - s_whip_h

s_whip_v: .ascii "│"
s_whip_v_len = . - s_whip_v

s_heart: .ascii "♥"
s_heart_len = . - s_heart

s_wall_h: .ascii "═"
s_wall_h_len = . - s_wall_h

s_wall_v: .ascii "║"
s_wall_v_len = . - s_wall_v

s_wall_tl: .ascii "╔"
s_wall_tl_len = . - s_wall_tl

s_wall_tr: .ascii "╗"
s_wall_tr_len = . - s_wall_tr

s_wall_bl: .ascii "╚"
s_wall_bl_len = . - s_wall_bl

s_wall_br: .ascii "╝"
s_wall_br_len = . - s_wall_br

s_wall_tj: .ascii "╦"
s_wall_tj_len = . - s_wall_tj

s_wall_bj: .ascii "╩"
s_wall_bj_len = . - s_wall_bj

s_wall_lj: .ascii "╠"
s_wall_lj_len = . - s_wall_lj

s_wall_rj: .ascii "╣"
s_wall_rj_len = . - s_wall_rj

s_wall_xj:.ascii "╬"
s_wall_xj_len = . - s_wall_xj

s_wall_shade: .ascii "▩"
s_wall_shade_len = . - s_wall_shade

s_wall_hash: .ascii "#"
s_wall_hash_len = . - s_wall_hash


@definicion de los codigos ansi/colores y sus longitudes (alineados a 4 bytes)
.balign 4
c_reset: .ascii "\x1b[0m"
c_reset_len = . - c_reset

c_wall_main: .ascii "\x1b[48;5;137m\x1b[37m"
c_wall_main_len = . - c_wall_main

c_wall_alt1: .ascii "\x1b[48;5;58m\x1b[38;5;22m"
c_wall_alt1_len = . - c_wall_alt1

c_wall_alt2: .ascii "\x1b[48;5;64m\x1b[38;5;22m"
c_wall_alt2_len = . - c_wall_alt2

c_diamond: .ascii "\x1b[95m"
c_diamond_len = . - c_diamond

c_rock: .ascii "\x1b[38;5;245m"
c_rock_len = . - c_rock

c_player_ok: .ascii "\x1b[38;5;223m"
c_player_ok_len = . - c_player_ok

c_player_hurt: .ascii "\x1b[91m"
c_player_hurt_len = . - c_player_hurt

c_exit: .ascii "\x1b[36m"
c_exit_len = . - c_exit

c_enemy_h: .ascii "\x1b[32m"
c_enemy_h_len = . - c_enemy_h

c_enemy_v: .ascii "\x1b[31m"
c_enemy_v_len = . - c_enemy_v

c_red: .ascii "\x1b[91m"
c_red_len = . - c_red

c_green: .ascii "\x1b[92m"
c_green_len = . - c_green

c_blue: .ascii "\x1b[94m"
c_blue_len = . - c_blue

c_bush: .ascii "\x1b[92m"
c_bush_len = . - c_bush

c_whip: .ascii "\x1b[38;5;130m"
c_whip_len = . - c_whip

c_heart_lost:.ascii "\x1b[38;5;240m"
c_heart_lost_len = . - c_heart_lost
.balign 4

@panel lateral y explorador
.section .rodata
.balign 4

.global p_col_titulo, p_col_titulo_len
.global p_col_tecla, p_col_tecla_len
.global p_col_gema, p_col_gema_len
.global p_txt_controles, p_txt_controles_len
.global lista_controles
.global p_txt_puntos, p_txt_puntos_len
.global p_sym_gema, p_sym_gema_len
.global p_txt_eq_mas, p_txt_eq_mas_len
.global p_txt_pts_suf, p_txt_pts_suf_len
.global p_txt_elim_ene, p_txt_elim_ene_len
.global p_txt_tiempo_pts, p_txt_tiempo_pts_len
.global p_sangria, p_sangria_len
.global p_dos_espacios, p_dos_espacios_len
.global p_bloque_doble, p_bloque_doble_len
.global sprite_explorador
.global mapa_colores_sprite

p_col_titulo:   .ascii "\x1b[1m\x1b[96m"
.balign 4
p_col_titulo_len:   .word 9

p_col_tecla:    .ascii "\x1b[93m"
.balign 4
p_col_tecla_len:    .word 5

p_col_gema: .ascii "\x1b[95m"
.balign 4
p_col_gema_len: .word 5

p_txt_controles: .ascii "CONTROLES"
.balign 4
p_txt_controles_len: .word 9

t_k1: .ascii "WASD / Flechas"
.balign 4
t_k1_len:   .word 14
t_d1:   .ascii "  Mover"                       @descripcion alineada a la columna 16, igual que Render.h
t_d1_len_val = . - t_d1                        @largo calculado del texto
.balign 4
t_d1_len:   .word t_d1_len_val

t_k2: .ascii "E"
.balign 4
t_k2_len:   .word 1
t_d2: .ascii "               Latigo"           @estaba repetida como t_d1, ahora t_d2 y alineada
t_d2_len_val = . - t_d2                        @largo calculado del texto
.balign 4
t_d2_len:   .word t_d2_len_val
t_k3:   .ascii "P"                           @mayuscula como en Render.h
.balign 4
t_k3_len:   .word 1
t_d3:   .ascii "               Pausa"            @descripcion alineada a la columna 16
t_d3_len_val = . - t_d3                        @largo calculado del texto
.balign 4
t_d3_len:   .word t_d3_len_val

t_k4: .ascii "R"
.balign 4
t_k4_len: .word 1
t_d4: .ascii "               Reiniciar nivel"  @descripcion alineada a la columna 16
t_d4_len_val = . - t_d4                        @largo calculado del texto
.balign 4
t_d4_len:   .word t_d4_len_val

t_k5: .ascii "ESC"
.balign 4
t_k5_len:   .word 3
t_d5:   .ascii "             Salir"             @descripcion alineada a la columna 16
t_d5_len_val = . - t_d5                        @largo calculado del texto
.balign 4
t_d5_len:   .word t_d5_len_val

lista_controles:
    .word t_k1, t_k1_len, t_d1, t_d1_len
    .word t_k2, t_k2_len, t_d2, t_d2_len
    .word t_k3, t_k3_len, t_d3, t_d3_len
    .word t_k4, t_k4_len, t_d4, t_d4_len
    .word t_k5, t_k5_len, t_d5, t_d5_len

p_txt_puntos:   .ascii "PUNTOS"
.balign 4
p_txt_puntos_len: .word 6

p_sym_gema: .ascii "♦"
p_sym_gema_len_val = . - p_sym_gema
.balign 4
p_sym_gema_len: .word p_sym_gema_len_val      

p_txt_eq_mas:   .ascii " = +"
.balign 4
p_txt_eq_mas_len: .word 4

p_txt_pts_suf: .ascii " puntos"               
.balign 4
p_txt_pts_suf_len:  .word 7

p_txt_elim_ene: .ascii "Eliminar enemigo = +"
.balign 4
p_txt_elim_ene_len: .word 20                  
p_txt_tiempo_pts: .ascii "Tiempo sobrante = +5 pts/seg"
.balign 4
p_txt_tiempo_pts_len: .word 28

p_sangria:  .ascii "        "
.balign 4
p_sangria_len:  .word 6

p_dos_espacios: .ascii "    "
.balign 4
p_dos_espacios_len: .word 2

p_bloque_doble: .ascii "██"
p_bloque_doble_len_val = . - p_bloque_doble
.balign 4
p_bloque_doble_len: .word p_bloque_doble_len_val

@Filas del sprite
sp_r0: .ascii "..rRRRr.."
sp_r1: .ascii ".rRRRRRr."
sp_r2: .ascii "rRRRRRRRr"
sp_r3: .ascii "rRRRRRRRr"
sp_r4: .ascii ".rRRRRRr."
sp_r5: .ascii ".SrrrrrS."
sp_r6: .ascii ".YHHHHHY."
sp_r7: .ascii ".YhhhhhY."
sp_r8: .ascii ".YHHHHHY."
sp_r9: .ascii ".YSESESY."
sp_r10: .ascii ".YSSSSSY."
sp_r11: .ascii ".YYBBBYY."      @faltaba el noveno caracter
sp_r12: .ascii "..YYYYY.."
sp_r13: .ascii "..KK.KK.."
.balign 4

sprite_explorador:
    .word sp_r0, 9
    .word sp_r1, 9
    .word sp_r2, 9
    .word sp_r3, 9
    .word sp_r4, 9
    .word sp_r5, 9
    .word sp_r6, 9
    .word sp_r7, 9
    .word sp_r8, 9
    .word sp_r9, 9
    .word sp_r10, 9
    .word sp_r11, 9
    .word sp_r12, 9
    .word sp_r13, 9

c_px_H: .ascii "\x1b[38;5;94m"
c_px_H_len = . - c_px_H
c_px_h: .ascii "\x1b[38;5;130m"
c_px_h_len = . - c_px_h
c_px_S: .ascii "\x1b[38;5;180m"
c_px_S_len = . - c_px_S
c_px_E: .ascii "\x1b[38;5;232m"
c_px_E_len = . - c_px_E
c_px_Y: .ascii "\x1b[38;5;178m"
c_px_Y_len = . - c_px_Y
c_px_B: .ascii "\x1b[38;5;94m"
c_px_B_len = . - c_px_B
c_px_K: .ascii "\x1b[38;5;240m"
c_px_K_len = . - c_px_K
c_px_R: .ascii "\x1b[38;5;245m"
c_px_R_len = . - c_px_R
c_px_r: .ascii "\x1b[38;5;240m"
c_px_r_len = . - c_px_r
.balign 4

mapa_colores_sprite:
    .byte 'H', 0, 0, 0
    .word c_px_H, c_px_H_len
    .byte 'h', 0, 0, 0
    .word c_px_h, c_px_h_len
    .byte 'S', 0, 0, 0
    .word c_px_S, c_px_S_len
    .byte 'E', 0, 0, 0
    .word c_px_E, c_px_E_len
    .byte 'Y', 0, 0, 0
    .word c_px_Y, c_px_Y_len
    .byte 'B', 0, 0, 0
    .word c_px_B, c_px_B_len
    .byte 'K', 0, 0, 0
    .word c_px_K, c_px_K_len
    .byte 'R', 0, 0, 0
    .word c_px_R, c_px_R_len
    .byte 'r', 0, 0, 0
    .word c_px_r, c_px_r_len
    .byte 0, 0, 0, 0