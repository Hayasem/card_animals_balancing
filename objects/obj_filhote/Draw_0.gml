/// obj_filhote - Draw
// "pop" ao aparecer, rastejando (2 quadros) e, ao explodir, incha e se joga no alvo
var _k = (pop < 1) ? pop * (1 + sin(pop * pi) * 0.5) : 1;
var _frame = ((t div 12) mod 2);
var _dx = 0;
var _dy = 0;
var _a = 1;
var _cor = c_white;

if (morrendo) {
    _a = 1 - anim_m / 20;
    _k = 1 + (anim_m / 20) * 0.4;
}

// prestes a se alimentar (sobreviveu a uma vez do inimigo): treme de fome
if (!morrendo && alvo == noone && instance_exists(obj_jogo) && turno_nasceu < obj_jogo.turno) {
    _dx += sin(t * 0.5) * 1.5;
}

if (alvo != noone && espera_explodir <= 0) {
    if (anim_exp < 20) {                       // incha de sangue
        _k = 1 + (anim_exp / 20) * 0.6 + sin(anim_exp * 1.3) * 0.05;
        _cor = merge_color(c_white, make_color_rgb(255, 90, 90), anim_exp / 20);
    } else {                                   // se joga no alvo
        var _q = (anim_exp - 20) / 10;
        _dx = (alvo_x - x) * min(1, _q);
        _dy = (alvo_y - y) * min(1, _q) - sin(min(1, _q) * pi) * 40;
        _k = 1.6;
        _cor = make_color_rgb(255, 90, 90);
    }
}

var _dir = (lado == 0) ? 1 : -1;               // olha para o lado do inimigo
draw_sprite_ext(spr_filhote, _frame, x + _dx, y + _dy, global.ESC_APOIO * _k * _dir, global.ESC_APOIO * _k, 0, _cor, _a);
