/// obj_inseto - Draw
// "pop" ao aparecer, voo flutuando e asas batendo (2 quadros)
var _k = (pop < 1) ? pop * (1 + sin(pop * pi) * 0.5) : 1;
var _voo = sin(t * 0.12 + slot * 2) * 4;                   // sobe e desce
var _ox = sin(t * 0.07 + slot) * 2;                        // balança de lado
var _frame = (t div 3) mod 2;                              // asas batendo

if (anim_ataque > 0) {                                     // bote do enxame
    var _q = sin((1 - anim_ataque / 20) * pi);
    _ox += lengthdir_x(40 * _q, ataque_dir);
    _voo += lengthdir_y(40 * _q, ataque_dir);
}

var _a = 1;
if (morrendo) {
    _a = 1 - anim_m / 20;
    _k = 1 + (anim_m / 20) * 0.5;
}

var _dir = (lado == 0) ? 1 : -1;                           // olha para o lado do inimigo
draw_sprite_ext(sprite_index, _frame, x + _ox, y + _voo, global.ESC_APOIO * _k * _dir, global.ESC_APOIO * _k, 0, c_white, _a);
