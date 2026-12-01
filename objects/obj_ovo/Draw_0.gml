/// obj_ovo - Draw
// "pop" ao aparecer: cresce passando um pouco do tamanho e volta
var _k = (pop < 1) ? pop * (1 + sin(pop * pi) * 0.5) : 1;

// prestes a chocar: chacoalha
var _rot = 0;
if (!quebrando && instance_exists(obj_jogo) && turno_botado < obj_jogo.turno) {
    _rot = sin(t * 0.45) * 12;
}

var _frame = 0;
var _a = 1;
if (quebrando) {
    _frame = 1;                       // quadro rachado
    _a = 1 - anim_q / 24;
    _k = 1 + (anim_q / 24) * 0.4;
}

draw_sprite_ext(spr_ovo, _frame, x, y, global.ESC_APOIO * _k, global.ESC_APOIO * _k, _rot, c_white, _a);
