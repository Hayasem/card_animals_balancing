/// obj_jogo - Draw (tabuleiro, atrás das cartas)

// mesa em pixel art (desenhada em 960x540, ampliada 2x = 1920x1080)
draw_sprite_ext(spr_mesa, 0, 0, 0, 2, 2, 0, c_white, 1);
// a frente da mesa continua para baixo (aparece quando a câmera desce para a mão)
draw_sprite_part_ext(spr_mesa, 0, 0, 456, 960, 84, 0, room_height, 2, 2, c_white, 1);
// feltro (sprite próprio, 2,5x) com sombra
draw_sprite_ext(spr_feltro, 0, FELTRO_X + 3 * FELTRO_ESC, FELTRO_Y + 4 * FELTRO_ESC, FELTRO_ESC, FELTRO_ESC, 0, c_black, 0.35);
draw_sprite_ext(spr_feltro, 0, FELTRO_X, FELTRO_Y, FELTRO_ESC, FELTRO_ESC, 0, c_white, 1);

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
            draw_sprite_ext(spr_gema, 0, _gx, apoio_y[_l], global.ESC_APOIO, global.ESC_APOIO, 0, c_white, 1);
        }
    }
}

// terreno de cada lado: o seu na moldura, o do inimigo acima dela (ao trocar, a carta "vira")
for (var _l = 0; _l < 2; _l++) {
    var _tx = ter_x[_l];
    var _ty = ter_y[_l];
    var _te = ter_esc[_l];
    var _ter = (terreno_anim[_l] > 20) ? terreno_anterior[_l] : terreno[_l];
    var _kx = (terreno_anim[_l] > 0) ? abs(cos((1 - terreno_anim[_l] / 40) * pi)) : 1;
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if (_ter == "nenhum") {
        draw_set_alpha(0.75);
        draw_set_color(make_color_rgb(226, 190, 145));
        draw_text_transformed(_tx + 32 * _te, _ty + 38 * _te, (_l == 0) ? "Seu terreno" : "Terreno inimigo", TXT_ESC, TXT_ESC, 0);
        draw_text_transformed(_tx + 32 * _te, _ty + 50 * _te, "(vazio)", TXT_ESC, TXT_ESC, 0);
        draw_set_alpha(1);
    } else {
        var _spr_ter = (_ter == "pantano") ? spr_terreno_pantano : spr_terreno_fazenda;
        // sombra
        draw_sprite_ext(_spr_ter, 0, _tx + 3 * _te + 32 * _te * (1 - _kx), _ty + 4 * _te, _te * _kx, _te, 0, c_black, 0.35);
        // efeito de vento (onda bem leve, linha por linha)
        var _ix = _tx - 4 * _te + 36 * _te * (1 - _kx);   // canto da imagem (4px de margem em volta da carta)
        var _iy = _ty - 4 * _te + sin(t * 0.03 + _l) * 2;
        for (var _r = 0; _r < 96; _r += 2) {
            var _off = sin(t * 0.05 + _r * 0.15 + _l) * 0.5 * (_r / 96);   // mais forte embaixo (plantas)
            draw_sprite_part_ext(_spr_ter, 0, 0, _r, 72, 2, _ix + _off * _te * _kx, _iy + _r * _te, _te * _kx, _te, c_white, 1);
        }
    }
    // nome do slot embaixo dele
    draw_set_color(make_color_rgb(226, 190, 145));
    draw_text_transformed(_tx + 32 * _te, _ty + 88 * _te + 18, (_l == 0) ? "SEU TERRENO" : "TERRENO DO INIMIGO", TXT_ESC, TXT_ESC, 0);
    // placar: animais perdidos (5 = derrota), em cima do terreno de cada lado
    draw_set_color((perdas[_l] >= PERDAS_PARA_VENCER - 1) ? make_color_rgb(255, 120, 110) : make_color_rgb(226, 190, 145));
    draw_text_transformed(_tx + 32 * _te, _ty - 4 * _te - 22, "Perdidos: " + string(perdas[_l]) + "/" + string(PERDAS_PARA_VENCER), TXT_ESC, TXT_ESC, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// seu baralho (canto inferior direito). Na sua vez, se a carta da rodada ainda não foi comprada,
// ele brilha: clique para comprar.
var _n = array_length(baralho[0]);
var _de = DECK_ESC;
var _pode_comprar = compra_pendente && _n > 0 && (fase == "jogador_acao" || fase == "jogador_escolhe_ativo") && espera <= 0;
if (_n > 0) {
    draw_sprite_ext(spr_carta_verso, 0, DECK_X + 5, DECK_Y + 6, _de, _de, 0, c_black, 0.35);   // sombra
    for (var _k = 0; _k < min(_n, 4); _k++) {
        draw_sprite_ext(spr_carta_verso, 0, DECK_X - _k, DECK_Y - _k * 2, _de, _de, 0, c_white, 1);
    }
    if (_pode_comprar) {
        var _kt = min(_n, 4) - 1;
        draw_set_alpha(0.4 + 0.6 * (0.5 + 0.5 * sin(t * 0.2)));
        draw_set_color(c_yellow);
        draw_roundrect_ext(DECK_X - _kt - 4, DECK_Y - _kt * 2 - 4, DECK_X - _kt + 64 * _de + 4, DECK_Y - _kt * 2 + 88 * _de + 4, 8, 8, true);
        draw_roundrect_ext(DECK_X - _kt - 5, DECK_Y - _kt * 2 - 5, DECK_X - _kt + 64 * _de + 5, DECK_Y - _kt * 2 + 88 * _de + 5, 9, 9, true);
        draw_set_alpha(1);
    }
}
draw_set_halign(fa_center);
draw_set_color(_pode_comprar ? c_yellow : make_color_rgb(226, 190, 145));
draw_text_transformed(DECK_X + 32 * _de, DECK_Y + 88 * _de + 8, _pode_comprar ? "Clique para comprar" : "Baralho: " + string(_n), TXT_ESC, TXT_ESC, 0);
draw_set_halign(fa_left);
