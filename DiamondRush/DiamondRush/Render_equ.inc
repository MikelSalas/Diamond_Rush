@Offsets de Struct EstadoRender
@Basicamente asigna un valor a la variable
.equ OFF_MAPA, 0
.equ OFF_ENTIDADES, 4
.equ OFF_GLIFOS_PARED, 8
.equ OFF_SALIDA, 12
.equ OFF_LEN_SALIDA, 16
.equ OFF_CAP_SALIDA, 20
.equ OFF_HUD, 24
.equ OFF_FINAL_BUF, 104
.equ OFF_PREVIO_BUF, 1864
.equ OFF_PUERTA1, 3624
.equ OFF_PUERTA2, 3625
.equ OFF_PUERTA3, 3626
.equ OFF_JUGADOR_HERIDO, 3627
.equ OFF_PANEL_PENDIENTE, 3628

@Constantes de configuracion
.equ MAP_WIDTH, 40
.equ MAP_HEIGHT, 20
.equ HUD_ROWS, 2
.equ TOTAL_ROWS, 22
.equ TOTAL_CELLS, 880
.equ MARGEN_IZQ, 15
.equ MARGEN_SUP, 2

@CellType enumeracion pero en gas
.equ CELL_EMPTY, 0
.equ CELL_WALL, 1
.equ CELL_DIAMOND, 2
.equ CELL_ROCK, 3
.equ CELL_PLAYER, 4
.equ CELL_EXIT, 5
.equ CELL_ENEMY, 6
.equ CELL_ENEMY_H, 7
.equ CELL_ENEMY_V, 8
.equ CELL_BUTTON, 9
.equ CELL_BUTTON_G, 10
.equ CELL_BUTTON_B, 11
.equ CELL_DOOR, 12
.equ CELL_DOOR_G, 13
.equ CELL_DOOR_B, 14
.equ CELL_BUSH, 15
.equ CELL_WHIP_H, 16
.equ CELL_WHIP_V, 17
.equ CELL_HEART, 18

@indice de los glifos para la tabla
.equ GLYPH_SPACE, 0
.equ GLYPH_DIAMOND, 1
.equ GLYPH_ROCK, 2
.equ GLYPH_PLAYER, 3
.equ GLYPH_EXIT, 4
.equ GLYPH_ENEMY, 5
.equ GLYPH_BUTTON, 6
.equ GLYPH_DOOR, 7
.equ GLYPH_BUSH, 8
.equ GLYPH_WHIP_H, 9
.equ GLYPH_WHIP_V, 10
.equ GLYPH_HEART, 11
.equ GLYPH_WALL_H, 12
.equ GLYPH_WALL_V, 13
.equ GLYPH_WALL_TL, 14
.equ GLYPH_WALL_TR, 15
.equ GLYPH_WALL_BL, 16
.equ GLYPH_WALL_BR, 17
.equ GLYPH_WALL_TJ, 18
.equ GLYPH_WALL_BJ, 19
.equ GLYPH_WALL_LJ, 20
.equ GLYPH_WALL_RJ, 21
.equ GLYPH_WALL_XJ, 22
.equ GLYPH_WALL_SHADE, 23
.equ GLYPH_WALL_HASH, 24
.equ GLYPH_DOOR_OPEN, 25     @puerta abierta (la cerrada sigue siendo GLYPH_DOOR)

@indice para la tabla de colores
.equ COLOR_RESET, 0
.equ COLOR_WALL_MAIN, 1
.equ COLOR_WALL_ALT1, 2
.equ COLOR_WALL_ALT2, 3
.equ COLOR_DIAMOND, 4
.equ COLOR_ROCK, 5
.equ COLOR_PLAYER_OK, 6
.equ COLOR_PLAYER_HURT, 7
.equ COLOR_EXIT, 8
.equ COLOR_ENEMY_H, 9
.equ COLOR_ENEMY_V, 10
.equ COLOR_RED, 11
.equ COLOR_GREEN, 12
.equ COLOR_BLUE, 13
.equ COLOR_BUSH, 14
.equ COLOR_WHIP, 15
.equ COLOR_HEART_LOST, 16
