#include <sstream>
#include "Render.h"
#include "HUD.h"
int main() {
    Render r(MAP_HEIGHT, MAP_WIDTH);
    const string glifos[] = {"═","║","╔","╗","╚","╝","╦","╩","╠","╣","╬","▩","#"};
    unsigned s = 12345;
    auto rnd = [&]() { s = s * 1103515245u + 12345u; return (s >> 16) & 0x7fff; };
    CellType fijos[] = {CellType::EMPTY, CellType::WALL, CellType::EXIT, CellType::BUTTON, CellType::BUTTON_G, CellType::BUTTON_B,
                        CellType::DOOR, CellType::DOOR_G, CellType::DOOR_B, CellType::BUSH};
    CellType ents[] = {CellType::EMPTY, CellType::EMPTY, CellType::EMPTY, CellType::DIAMOND, CellType::ROCK, CellType::PLAYER, CellType::ENEMY_H,
                       CellType::ENEMY_V, CellType::WHIP_H, CellType::WHIP_V, CellType::HEART};
    for (int row = 0; row < MAP_HEIGHT; row++) for (int c = 0; c < MAP_WIDTH; c++) {
        bool borde = row == 0 || c == 0 || row == MAP_HEIGHT-1 || c == MAP_WIDTH-1;
        r.getMapBuffer().setValue(row, c, borde ? CellType::WALL : fijos[rnd() % 10]);
        r.getEntitiesBuffer().setValue(row, c, ents[rnd() % 11]);
        r.getWallGlyphBuffer().setValue(row, c, glifos[rnd() % 13]);
    }
    r.setPuertaAbierta(0, true); r.setPuertaAbierta(2, true);
    r.setJugadorHerido(true);
    GameStats st{70, 1234, 272, 2};
    HUD hud(r.getHUDBuffer()); hud.draw(st);
    std::ostringstream ss; auto old = std::cout.rdbuf(ss.rdbuf());
    r.forceFullRedraw(); r.combineBuffers(); r.renderDifferential();
    // segundo frame sin cambios + un cambio
    r.getEntitiesBuffer().setValue(5, 5, CellType::ROCK); r.setJugadorHerido(false);
    r.combineBuffers(); r.renderDifferential();
    std::cout.rdbuf(old);
    std::cout << ss.str();
}
