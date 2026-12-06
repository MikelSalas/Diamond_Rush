# ============================================================
# Diamond Rush - Makefile
#   make        -> DiamondRush      (en Raspberry de 32 bits usa el render en ensamblador; en otro equipo, C++)
#   make asm    -> DiamondRush      (fuerza el render en ensamblador; solo ARM de 32 bits)
#   make cpp    -> DiamondRush_cpp  (mismo juego con el render en C++, para comparar tiempos)
#   make clean
# ============================================================
CXX      := g++
AS       := as
CXXFLAGS := -std=c++17 -O2 -Wall -pthread
# Render_funciones.s usa udiv y movw: el ensamblador necesita saber que el procesador es un Cortex-A72
ASFLAGS  := -mcpu=cortex-a72 -I.
# El ensamblador guarda direcciones absolutas (ldr =tabla, .word simbolo): se enlaza sin PIE para evitar avisos/errores de DT_TEXTREL
LDFLAGS_ASM := -no-pie

HEADERS    := $(wildcard *.h)
ARCH       := $(shell uname -m)
TARGET     := DiamondRush
TARGET_CPP := DiamondRush_cpp

# ARM de 32 bits (armv7l / armv8l en Raspberry Pi OS de 32 bits): ensamblador. Cualquier otro equipo: C++
ifneq (,$(filter armv7l armv8l,$(ARCH)))
all: asm
else
all: cpp-default
endif

asm: check-arm $(TARGET)

check-arm:
ifeq (,$(filter armv7l armv8l,$(ARCH)))
	$(error El render en ensamblador es para ARM de 32 bits (uname -m = armv7l o armv8l) y este equipo es $(ARCH). Use "make" o "make cpp")
endif

$(TARGET): DiamondRush.cpp $(HEADERS) Render_funciones.o Render_tablas.o
	$(CXX) $(CXXFLAGS) -DUSAR_ARM_RENDER=1 DiamondRush.cpp Render_funciones.o Render_tablas.o -o $@ $(LDFLAGS_ASM)

Render_funciones.o: Render_funciones.s Render_equ.inc
	$(AS) $(ASFLAGS) $< -o $@

Render_tablas.o: Render_tablas.s Render_equ.inc
	$(AS) $(ASFLAGS) $< -o $@

cpp: $(TARGET_CPP)

$(TARGET_CPP): DiamondRush.cpp $(HEADERS)
	$(CXX) $(CXXFLAGS) -DUSAR_ARM_RENDER=0 DiamondRush.cpp -o $@

# En equipos que no son ARM de 32 bits el ejecutable principal tambien se llama DiamondRush
cpp-default: DiamondRush.cpp $(HEADERS)
	$(CXX) $(CXXFLAGS) -DUSAR_ARM_RENDER=0 DiamondRush.cpp -o $(TARGET)

clean:
	rm -f $(TARGET) $(TARGET_CPP) *.o benchmark.csv

.PHONY: all asm check-arm cpp cpp-default clean
