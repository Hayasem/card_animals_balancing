/// obj_pintinho - Draw
var _k = (pop < 1) ? pop * (1 + sin(pop * pi) * 0.5) : 1;

// pulinhos, achatando quando encosta no chão
var _pulo = abs(sin(t * 0.1)) * 5;
if (fugindo) _pulo = abs(sin(t * 0.4)) * 8;
var _achata = 1 + (1 - min(1, _pulo / 2)) * 0.15;

var _dir = (lado == 0) ? 1 : -1;            // olha pro lado do inimigo
if (fugindo) _dir = (slot == 0) ? -1 : 1;   // olha pra onde está correndo

var _frame = ((t div 40) mod 5 == 0) ? 1 : 0;   // pisca de vez em quando

draw_sprite_ext(spr_pintinho, _frame, x, y - _pulo, global.ESC_APOIO * _k * _achata * _dir, global.ESC_APOIO * _k / _achata, 0, c_white, 1);
