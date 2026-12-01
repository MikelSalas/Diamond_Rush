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

s_door: .ascii "H"
s_door_len = . - s_door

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

c_wall_alt1: .ascii "\x1b[48;5;94m\x1b[37m"
c_wall_alt1_len = . - c_wall_alt1

c_wall_alt2: .ascii "\x1b[48;5;180m\x1b[30m"
c_wall_alt2_len = . - c_wall_alt2

c_diamond: .ascii "\x1b[95m"
c_diamond_len = . - c_diamond

c_rock: .ascii "\x1b[37m"
c_rock_len = . - c_rock

c_player_ok: .ascii "\x1b[93m"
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

c_whip: .ascii "\x1b[97m"
c_whip_len = . - c_whip

c_heart_lost:.ascii "\x1b[38;5;240m"
c_heart_lost_len = . - c_heart_lost
.balign 4