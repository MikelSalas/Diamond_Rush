#pragma once
#include <cstddef>
#include <cstdint>
#include "Constantes.h"
#include "Tipos.h"

//para cuando corra en raspberry pi
#ifndef USAR_ARM_RENDER
#if defined(__arm__)
#define USAR_ARM_RENDER 1
#else
#define USAR_ARM_RENDER 0
#endif
#endif

//Un bloque de estados que guarda punteros y los buffers
struct EstadoRender {
	const uint8_t* mapa;
	const uint8_t* entidades;
	const uint8_t* glifosPared;
	char* salida;
	int lenSalida;
	int capSalida;
	uint8_t hud[2][40];
	uint16_t finalBuf[22][40];
	uint16_t previoBuf[22][40];
	uint8_t puertasAbiertas[3];
	uint8_t jugadorHerido;
	uint8_t panelPendiente;
	uint8_t pad[3];
};

//Verificador de tamaños y de offsets para evitar inconsistencias
static_assert(MAP_WIDTH == 40, "MAP_WIDTH debe ser 40");
static_assert(MAP_HEIGHT == 20, "MAP_HEIGHT debe ser 20");
static_assert(static_cast<int>(CellType::EMPTY) == 0, "CellType::Empty debe ser 0");

#if UINTPTR_MAX == 0xFFFFFFFFu
static_assert(offsetof(EstadoRender, mapa) == 0, "Offset incorrecto: mapa");
static_assert(offsetof(EstadoRender, entidades) == 4, "Offset incorrecto: entidades");
static_assert(offsetof(EstadoRender, glifosPared) == 8, "Offset incorrecto: glifosPared");
static_assert(offsetof(EstadoRender, salida) == 12, "Offset incorrecto: salida");
static_assert(offsetof(EstadoRender, lenSalida) == 16, "Offset incorrecto: lenSalida");
static_assert(offsetof(EstadoRender, capSalida) == 20, "Offset incorrecto: capSalida");
static_assert(offsetof(EstadoRender, hud) == 24, "Offset incorrecto: hud");
static_assert(offsetof(EstadoRender, finalBuf) == 104, "Offset incorrecto: finalBuf");
static_assert(offsetof(EstadoRender, previoBuf) == 1864, "Offset incorrecto: previoBuf");
static_assert(offsetof(EstadoRender, puertasAbiertas) == 3624, "Offset incorrecto: puertasAbiertas");
static_assert(offsetof(EstadoRender, jugadorHerido) == 3627, "Offset incorrecto: jugadorHerido");
static_assert(offsetof(EstadoRender, panelPendiente) == 3628, "Offset incorrecto: panelPendiente");
static_assert(sizeof(EstadoRender) == 3632, "Bad sizeof(EstadoRender)");
#endif

//Declaration de nombre de funciones que se van a utilizar en ensamblador
//UTILIZAR LOS MISMOS NOMBRES pARA FUNCIONES
extern "C" {
	void render_init(EstadoRender* st, const uint8_t* mapa, const uint8_t* entidades, const uint8_t* glifosPared, char* salida, int capSalida);
	void render_set_jugador_herido(EstadoRender* st, int herido);
	void render_set_puerta_abierta(EstadoRender* st, int idx, int abierta);
	void render_force_full_redraw(EstadoRender* st);
	void combinar_buffer(EstadoRender* st);        // mapa + entidades + HUD -> finalBuf
	void render_diferencial(EstadoRender* st);     // compara finalBuf con previoBuf y escribe el texto ANSI
	void render_panel_lateral(EstadoRender* st);   // panel de controles (la llama render_diferencial)
	int anexar(char* dst, int len, int cap, const char* src, int srcLen);
	int numeroATexto(char* dst, unsigned int n);   // antes numAText: el .s lo exporta como numeroATexto
	int irA(char* dst, int len, int cap, int row, int col);
}

