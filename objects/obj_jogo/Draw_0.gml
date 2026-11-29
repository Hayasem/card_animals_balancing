/// obj_jogo - Draw (tabuleiro, atrás das cartas)

// mesa em pixel art (desenhada em 683x384, ampliada 2x)
draw_sprite_ext(spr_mesa, 0, 0, 0, 2, 2, 0, c_white, 1);
// a frente da mesa continua para baixo (aparece quando a câmera desce para a mão)
draw_sprite_part_ext(spr_mesa, 0, 0, 300, 683, 84, 0, room_height, 2, 2, c_white, 1);

// luz das velas: soma de cor que tremula
gpu_set_blendmode(bm_add);
for (var _v = 0; _v < array_length(velas); _v++) {
    var _f = 1 + sin(t * 0.3 + _v * 2) * 0.06 + random_range(-0.03, 0.03);
    draw_circle_color(velas[_v][0], velas[_v][1] - 12, 110 * _f, make_color_rgb(60, 36, 10), c_black, false);
}
gpu_set_blendmode(bm_normal);
for (var _v = 0; _v < array_length(velas); _v++) {
    draw_sprite_ext(spr_chama, (t div 6 + _v) mod 3, velas[_v][0], velas[_v][1], 2, 2, 0, c_white, 1);
}

// gemas esparramadas
for (var _l = 0; _l < 2; _l++) {
    for (var _i = 0; _i < 3; _i++) {
        if (gema[_l][_i] > 0) {
            var _gx = centro_x + (_i - 1) * apoio_dx;
            draw_sprite_ext(spr_gema, 0, _gx, apoio_y[_l], 2, 2, 0, c_white, 1);
        }
    }
}

// carta de terreno em campo (ao trocar, ela "vira": encolhe, troca o desenho e abre de novo)
var _ter = (terreno_anim > 20) ? terreno_anterior : terreno_atual;
var _kx = (terreno_anim > 0) ? abs(cos((1 - terreno_anim / 40) * pi)) : 1;

if (_ter == "nenhum") {
    // começo da partida: espaço vazio, ninguém joga em casa
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_alpha(0.75);
    draw_set_color(make_color_rgb(226, 190, 145));
    draw_text(terreno_x + 64, terreno_y + 76, "Sem terreno");
    draw_text(terreno_x + 64, terreno_y + 100, "(ninguem em casa)");
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
} else {
    var _spr_ter = (_ter == "pantano") ? spr_terreno_pantano : spr_terreno_fazenda;

    // sombra
    draw_sprite_ext(_spr_ter, 0, terreno_x + 6 + 64 * (1 - _kx), terreno_y + 8, 2 * _kx, 2, 0, c_black, 0.35);

    // efeito de vento (onda bem leve, linha por linha)
    var _ix = terreno_x - 4 * 2 + 72 * (1 - _kx);   // canto da imagem (4px de margem em volta da carta)
    var _iy = terreno_y - 4 * 2 + sin(t * 0.03) * 2;
    for (var _r = 0; _r < 96; _r += 2) {
        var _off = sin(t * 0.05 + _r * 0.15) * 0.5 * (_r / 96);   // mais forte embaixo (plantas)
        draw_sprite_part_ext(_spr_ter, 0, 0, _r, 72, 2, _ix + _off * 2 * _kx, _iy + _r * 2, 2 * _kx, 2, c_white, 1);
    }
}

// contador de enraizamento embaixo do terreno
if (enraizado > 0) {
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(150, 220, 120));
    draw_text(terreno_x + 64, terreno_y + 196, "Enraizado: " + string(enraizado) + " turno(s)");
    draw_set_halign(fa_left);
}

// montes de compra (baralho) dos dois lados
for (var _l = 0; _l < 2; _l++) {
    var _n = array_length(baralho[_l]);
    var _dx = (_l == 0) ? DECK_X : DECK_INI_X;
    var _dy = (_l == 0) ? DECK_Y : DECK_INI_Y;
    var _de = (_l == 0) ? 1.2 : 1;
    if (_n > 0) {
        draw_sprite_ext(spr_carta_verso, 0, _dx + 5, _dy + 6, _de, _de, 0, c_black, 0.35);   // sombra
        for (var _k = 0; _k < min(_n, 4); _k++) {
            draw_sprite_ext(spr_carta_verso, 0, _dx - _k, _dy - _k * 2, _de, _de, 0, c_white, 1);
        }
    }
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(226, 190, 145));
    draw_text(_dx + 32 * _de, _dy + 88 * _de + 6, "Baralho: " + string(_n));
    draw_set_halign(fa_left);
}

// mão do inimigo (cartas viradas)
draw_set_color(make_color_rgb(226, 190, 145));
draw_text(24, 12, "Mao do inimigo: " + string(array_length(mao[1])));
for (var _i = 0; _i < array_length(mao[1]); _i++) {
    draw_sprite_ext(spr_carta_verso, 0, 28 + _i * 30, 38, 1, 1, 0, c_black, 0.35);   // sombra
    draw_sprite_ext(spr_carta_verso, 0, 24 + _i * 30, 34, 1, 1, sin(t * 0.04 + _i) * 2, c_white, 1);
}
