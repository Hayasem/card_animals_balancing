/// obj_carta - Draw
// Monta a carta peça por peça, já girada e com os efeitos de animação.
var _s = escala;

// ---------- deformação: squash & stretch ----------
var _sx = 1;
var _sy = 1;
if (anim_squash > 0) {
    var _p = anim_squash / 20;
    var _k = sin(_p * pi * 2) * 0.12 * _p;
    _sx += _k;
    _sy -= _k;
}

// ---------- deslocamentos: tremida, bote e queda ----------
var _ox = 0;
var _oy = 0;
if (anim_shake > 0) {
    _ox += irandom_range(-3, 3) * (anim_shake / 18);
    _oy += irandom_range(-1, 1);
}
if (anim_ataque > 0) {
    var _q = sin((1 - anim_ataque / 24) * pi);
    _ox += lengthdir_x(46 * _q, ataque_dir);
    _oy += lengthdir_y(46 * _q, ataque_dir);
}
if (morrendo) _oy += anim_morte * 1.5;
_oy += afundar * 14 * _s;   // afunda um pouco quando está no brejo

// ---------- transformação usada pelo desenhar() ----------
dr_ex  = _s * _sx;
dr_ey  = _s * _sy;
dr_ang = angulo;
dr_c   = dcos(angulo);
dr_s   = dsin(angulo);
dr_px  = x + 32 * _s + _ox;   // pé da carta (centro de baixo)
dr_py  = y + 88 * _s + _oy;

var _ex = dr_ex;
var _ey = dr_ey;

// ---------- sombra na mesa ----------
var _sd = 5 + elevacao + (anim_ataque > 0 ? 8 : 0);
dr_px += _sd;
dr_py += _sd * 1.3;
desenhar(spr_carta_base, 0, 0, 0, 64, 88, 0, 0, _ex, _ey, c_black, 0.35 * alpha);
dr_px -= _sd;
dr_py -= _sd * 1.3;

// ---------- brilho de destaque (carta escolhível / alvo) ----------
if (destaque != -1) {
    var _ga = 0.45 + 0.4 * sin(t * 0.2);
    gpu_set_fog(true, destaque, 0, 0);
    desenhar(spr_carta_base, 0, 0, 0, 64, 88, -2.5, -2.5, _ex * 69 / 64, _ey * 93 / 88, c_white, _ga * alpha);
    gpu_set_fog(false, c_white, 0, 0);
}

// ---------- carta de item: é um desenho só ----------
if (e_item) {
    if (tipo == "terreno" && array_length(regiao) > 0) {
        // peça de terreno: o desenho todo apagado e só a parte desta peça em cores
        desenhar(spr_item, 0, item_ox, item_ox, 64, 88, 0, 0, _ex, _ey, make_color_rgb(55, 55, 70), alpha);
        for (var _i = 0; _i < array_length(regiao); _i++) {
            var _r = regiao[_i];
            desenhar(spr_item, 0, item_ox + _r[0], item_ox + _r[1], _r[2], _r[3], _r[0], _r[1], _ex, _ey, c_white, alpha);
        }
        // nome da peça embaixo, no mesmo giro da carta (ponto 32, 80 da carta)
        var _ny = (80 - 88) * dr_ey;
        var _nx = dr_px + _ny * dr_s;
        var _nyy = dr_py + _ny * dr_c;
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_alpha(alpha);
        draw_set_color(make_color_rgb(27, 20, 32));
        draw_text_transformed(_nx + 1, _nyy + 1, nome_peca, _ex * 0.5, _ey * 0.5, dr_ang);
        draw_set_color(c_white);
        draw_text_transformed(_nx, _nyy, nome_peca, _ex * 0.5, _ey * 0.5, dr_ang);
        draw_set_alpha(1);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    } else {
        desenhar(spr_item, 0, item_ox, item_ox, 64, 88, 0, 0, _ex, _ey, c_white, alpha);
    }
    exit;
}

// ---------- abas (desenhadas antes: ficam "atrás" da carta) ----------
if (mostrar_abas) {
    for (var _i = 0; _i < array_length(acoes); _i++) {
        var _frame = 0;
        if (aba_off[_i]) _frame = 2;
        else if (aba_hover == _i || aba_selecionada == _i || aba_brilho[_i]) _frame = 1;
        var _sai = (_frame == 1) ? 3 : 0;   // a aba "salta" pra fora
        var _tx = 60 + _sai;
        var _ty = 18 + 23 * _i;
        desenhar(spr_aba, _frame, 0, 0, 16, 20, _tx, _ty, _ex, _ey, c_white, alpha);
        // ícone (pulsa quando a aba está brilhando)
        var _is = aba_brilho[_i] ? 1 + abs(sin(t * 0.15)) * 0.25 : 1;
        desenhar(acao_icone[_i], 0, 0, 0, 10, 10, _tx + 10 - 5 * _is, _ty + 8 - 5 * _is, _ex * _is, _ey * _is, c_white, alpha);
        if (aba_num[_i] >= 0) desenhar(spr_numeros, clamp(aba_num[_i], 0, 9), 0, 0, 3, 5, _tx + 8, _ty + 14, _ex, _ey, c_white, alpha);
    }
}

// flash branco ao tomar dano: a "neblina" pinta tudo de branco
var _flash = (anim_flash > 0);
if (_flash) gpu_set_fog(true, c_white, 0, 0);

// ---------- base ----------
desenhar(spr_carta_base, 0, 0, 0, 64, 88, 0, 0, _ex, _ey, c_white, alpha);

// ---------- corações ----------
for (var _i = 0; _i < hp_max; _i++) {
    desenhar(spr_coracao, (_i < hp) ? 0 : 1, 0, 0, 7, 7, 5 + 8 * _i, 4, _ex, _ey, c_white, alpha);
}

// ---------- sobrevida (sanguessuga): gotas de sangue depois dos corações ----------
for (var _i = hp_max; _i < hp; _i++) {
    var _vs = 1 + abs(sin(t * 0.15)) * 0.25;   // pulsa: está inchando
    desenhar(spr_sobrevida, 0, 0, 0, 7, 7, 5 + 8 * _i + 3.5 - 3.5 * _vs, 4 + 3.5 - 3.5 * _vs, _ex * _vs, _ey * _vs, c_white, alpha);
}

// ---------- escudos (gotas de lama ao lado dos corações) ----------
for (var _i = 0; _i < escudo; _i++) {
    desenhar(spr_escudo, 0, 0, 0, 7, 7, 7 + 8 * hp_max + 8 * _i, 4, _ex, _ey, c_white, alpha);
}

// ---------- arte do animal ----------
// respiração: estica e encolhe de cima pra baixo, com o pé fixo no chão
var _resp = sin(t * 0.06) * 0.035;
var _aey  = _ey * (1 + _resp);
var _aly  = 17 + 56 - 56 * (1 + _resp);   // topo da arte em pixels da carta

// onda: desenha a arte em fatias de 2px, cada uma deslocada por um seno
var _amp = 0;
if (anim_wave > 0) _amp = 3 * (anim_wave / 36);
if (hover && !morrendo) _amp = max(_amp, 0.6);

if (_amp > 0) {
    for (var _r = 0; _r < 56; _r += 2) {
        var _off = sin(t * 0.35 + _r * 0.3) * _amp;
        desenhar(spr_arte, 0, 0, _r, 56, 2, 4 + _off, _aly + _r * (1 + _resp), _ex, _aey, c_white, alpha);
    }
} else {
    desenhar(spr_arte, 0, 0, 0, 56, 56, 4, _aly, _ex, _aey, c_white, alpha);
}

// ---------- ícone do habitat (pulsa quando está no terreno certo) ----------
var _no_habitat = (onde == "ativo" && instance_exists(obj_jogo) && habitat == obj_jogo.terreno[lado]);
var _hs = _no_habitat ? 1 + abs(sin(t * 0.08)) * 0.3 : 1;
desenhar(spr_icone_habitat, 0, 0, 0, 8, 8, 56 - 4 * _hs, 81 - 4 * _hs, _ex * _hs, _ey * _hs, c_white, alpha);

if (_flash) gpu_set_fog(false, c_white, 0, 0);

// ---------- escondido: água do brejo (sapo) ou vegetação (cobra) por cima ----------
if (afundar > 0.02) {
    var _mato = (esconde_estilo == "mato");
    gpu_set_fog(true, _mato ? make_color_rgb(50, 100, 40) : make_color_rgb(40, 90, 80), 0, 0);
    desenhar(spr_carta_base, 0, 0, 0, 64, 88, 0, 0, _ex, _ey, c_white, 0.5 * afundar * alpha);
    gpu_set_fog(false, c_white, 0, 0);
    draw_set_alpha(0.75 * afundar);
    if (_mato) {
        // folhas de capim balançando na frente da carta
        draw_set_color(make_color_rgb(110, 180, 70));
        for (var _w = 0; _w < 7; _w++) {
            var _bx = x + (6 + _w * 9) * _s;
            var _by = y + 86 * _s;
            var _ponta = sin(t * 0.06 + _w) * 3 * _s;
            draw_line_width(_bx, _by, _bx + _ponta, _by - (26 + (_w mod 3) * 8) * _s, 3);
        }
    } else {
        // ondinhas na superfície
        draw_set_color(make_color_rgb(150, 200, 180));
        for (var _w = 0; _w < 3; _w++) {
            var _wx = x + (10 + _w * 20 + sin(t * 0.08 + _w) * 4) * _s;
            var _wy = y + (60 + _w * 7) * _s;
            draw_line_width(_wx, _wy, _wx + 10 * _s, _wy, 2);
        }
    }
    draw_set_alpha(1);
}

// ---------- marcador de veneno (gotinha verde pulsando no canto) ----------
if (veneno > 0) {
    var _vs = 1 + abs(sin(t * 0.12)) * 0.25;
    desenhar(spr_veneno, 0, 0, 0, 7, 7, 55.5 - 3.5 * _vs, 7.5 - 3.5 * _vs, _ex * _vs, _ey * _vs, c_white, alpha);
}

// ---------- cor por cima (lama, trufa) ----------
if (anim_cor_t > 0) {
    gpu_set_fog(true, anim_cor, 0, 0);
    desenhar(spr_carta_base, 0, 0, 0, 64, 88, 0, 0, _ex, _ey, c_white, (anim_cor_t / 30) * 0.6 * alpha);
    gpu_set_fog(false, c_white, 0, 0);
}
