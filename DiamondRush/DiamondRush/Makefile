# ============================================================
# Diamond Rush - Makefile
#   make          -> DiamondRush      (en la Raspberry usa el render en ensamblador)
#   make cpp      -> DiamondRush_cpp  (mismo juego con el render en C++, para comparar tiempos)
#   make asm      -> DiamondRush      (fuerza el render en ensamblador; solo ARM de 32 bits)
#   make clean
# ============================================================
CXX      := g++
AS       := as
CXXFLAGS := -std=c++17 -O2 -Wall -pthread
# Render_funciones.s usa udiv y movw: el ensamblador necesita saber que el procesador es un Cortex-A72
ASFLAGS  := -mcpu=cortex-a72 -I.

HEADERS  := $(wildcard *.h)
ARCH     := $(shell uname -m)

TARGET     := DiamondRush
TARGET_CPP := DiamondRush_cpp

# En ARM de 32 bits (armv7l / armv8l en Raspberry Pi OS de 32 bits) se usa el ensamblador; en cualquier otro equipo, C++
ifneq (,$(filter armv7l armv8l,$(ARCH)))
all: asm
else
all: cpp-default
endif

asm: $(TARGET)

$(TARGET): DiamondRush.cpp $(HEADERS) Render_funciones.o Render_tablas.o
	$(CXX) $(CXXFLAGS) -DUSAR_ARM_RENDER=1 DiamondRush.cpp Render_funciones.o Render_tablas.o -o $@

Render_funciones.o: Render_funciones.s Render_equ.inc
	$(AS) $(ASFLAGS) $< -o $@

Render_tablas.o: Render_tablas.s Render_equ.inc
	$(AS) $(ASFLAGS) $< -o $@

cpp: $(TARGET_CPP)

$(TARGET_CPP): DiamondRush.cpp $(HEADERS)
	$(CXX) $(CXXFLAGS) -DUSAR_ARM_RENDER=0 DiamondRush.cpp -o $@

# En equipos que no son ARM el ejecutable principal tambien se llama DiamondRush
cpp-default: DiamondRush.cpp $(HEADERS)
	$(CXX) $(CXXFLAGS) -DUSAR_ARM_RENDER=0 DiamondRush.cpp -o $(TARGET)

# Prueba del render: dibuja el mismo mapa con C++ y con ensamblador y compara byte por byte (solo en la Raspberry)
test-render: test_render.cpp $(HEADERS) Render_funciones.o Render_tablas.o
	$(CXX) $(CXXFLAGS) -DUSAR_ARM_RENDER=0 test_render.cpp -o t_cpp
	$(CXX) $(CXXFLAGS) -DUSAR_ARM_RENDER=1 test_render.cpp Render_funciones.o Render_tablas.o -o t_asm
	./t_cpp > out_cpp.txt
	./t_asm > out_asm.txt
	@cmp out_cpp.txt out_asm.txt && echo "RENDER OK: ensamblador y C++ producen exactamente la misma salida"

clean:
	rm -f $(TARGET) $(TARGET_CPP) *.o t_cpp t_asm out_cpp.txt out_asm.txt

.PHONY: all asm cpp cpp-default test-render clean
