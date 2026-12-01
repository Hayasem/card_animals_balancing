/// obj_jogo - Draw GUI (painel, destaques, dicas e números flutuantes)
// O GUI é desenhado na TELA. Tudo que fica preso à mesa desconta cam_y.
draw_set_font(-1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _creme = make_color_rgb(226, 190, 145);
var _escuro = make_color_rgb(27, 20, 32);
var _pulso = 0.5 + 0.5 * sin(t * 0.2);

// ---------------- DIÁRIO (papel que desliza da borda esquerda) ----------------
var _tinta = make_color_rgb(70, 44, 26);
var _pdx = PAPEL_X + papel_off;
draw_sprite_ext(spr_papel, 0, _pdx + 8, PAPEL_Y + 10, PAPEL_ESC, PAPEL_ESC, 0, c_black, 0.35);   // sombra
draw_sprite_ext(spr_papel, 0, _pdx, PAPEL_Y, PAPEL_ESC, PAPEL_ESC, 0, c_white, 1);
// aba presa na borda direita do papel
var _tbx = _pdx + PAPEL_W - 6;
var _tby = PAPEL_Y + 145;
draw_set_color(_escuro);
draw_roundrect_ext(_tbx + 3, _tby + 4, _tbx + 47, _tby + 129, 10, 10, false);
draw_set_color(papel_hover ? make_color_rgb(116, 74, 44) : make_color_rgb(78, 48, 30));
draw_roundrect_ext(_tbx, _tby, _tbx + 44, _tby + 125, 10, 10, false);
draw_set_color(papel_hover ? c_yellow : _creme);
draw_roundrect_ext(_tbx, _tby, _tbx + 44, _tby + 125, 10, 10, true);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text_transformed(_tbx + 23, _tby + 62, "DIARIO", TXT_ESC, TXT_ESC, 90);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
// texto do diário (só quando aparece). Escrito em 1,25x: a largura 270 vira ~340 px no papel.
var _de_t = 1.25;
var _px = _pdx + 24;
var _py = PAPEL_Y + 24;
draw_set_color(_tinta);
draw_text_transformed(_px, _py, "Turno " + string(turno), 2, 2, 0);
var _modo_txt = online ? ((modo == "host") ? "Online (voce hospedou)" : "Online (convidado)")
                       : "CPU: " + ((DIFICULDADE == 0) ? "Facil" : ((DIFICULDADE == 1) ? "Normal" : "Dificil"));
draw_text_transformed(_px + 175, _py + 8, _modo_txt, _de_t, _de_t, 0);
draw_set_color(make_color_rgb(130, 40, 30));
draw_text_ext_transformed(_px, _py + 46, mensagem, 18, 270, _de_t, _de_t, 0);
draw_set_color(_tinta);
for (var _i = 0; _i < array_length(historico); _i++) {
    draw_set_alpha(1 - _i * 0.12);
    draw_text_ext_transformed(_px, _py + 130 + _i * 36, historico[_i], 15, 270, _de_t, _de_t, 0);
}
draw_set_alpha(1);

// ---------------- DESTAQUES ----------------
// escolher alvo da bicada
if (fase == "jogador_alvo") {
    draw_set_alpha(0.4 + 0.6 * _pulso);
    draw_set_color(make_color_rgb(255, 80, 80));
    var _ovos = alvos_extra_de(1);
    for (var _i = 0; _i < array_length(_ovos); _i++) {
        var _o = _ovos[_i];
        draw_roundrect_ext(_o.x - APOIO_R - 2, _o.y - APOIO_R - 2 - cam_y, _o.x + APOIO_R + 2, _o.y + APOIO_R + 2 - cam_y, 10, 10, true);
    }
    draw_set_alpha(1);
}

// sapo pode comer seus insetos de graça: contorno verde neles
if (fase == "jogador_acao" && espera <= 0 && ativo[0] != noone && ativo[0].tipo == "sapo") {
    draw_set_alpha(0.4 + 0.6 * _pulso);
    draw_set_color(make_color_rgb(120, 230, 120));
    var _meus = insetos_de(0, "");
    for (var _i = 0; _i < array_length(_meus); _i++) {
        var _b = _meus[_i];
        draw_roundrect_ext(_b.x - APOIO_R - 2, _b.y - APOIO_R - 2 - cam_y, _b.x + APOIO_R + 2, _b.y + APOIO_R + 2 - cam_y, 10, 10, true);
    }
    draw_set_alpha(1);
}

// ---------------- EXPLOSÃO DA SANGUESSUGA ----------------
if (explosao_fx > 0) {
    var _k = 1 - explosao_fx / 40;
    var _ex0 = explosao_x;
    var _ey0 = explosao_y - cam_y;
    draw_set_alpha(explosao_fx / 40);
    draw_set_color(make_color_rgb(200, 30, 50));
    draw_circle(_ex0, _ey0, 40 + _k * 240, true);
    draw_circle(_ex0, _ey0, 30 + _k * 180, true);
    for (var _i = 0; _i < 14; _i++) {          // respingos de sangue
        var _d = 20 + _k * (140 + (_i mod 4) * 40);
        draw_circle(_ex0 + lengthdir_x(_d, _i * 25.7), _ey0 + lengthdir_y(_d, _i * 25.7) + _k * _k * 60, 9 - _k * 6, false);
    }
    draw_set_alpha(1);
}

// ---------------- BOTÃO ENCERRAR TURNO ----------------
if (fase != "fim") {
    var _bx0 = BOTAO_X;
    var _by0 = BOTAO_Y - cam_y;
    var _bx1 = _bx0 + BOTAO_W;
    var _by1 = _by0 + BOTAO_H;
    var _pode_b = (fase == "jogador_acao" && espera <= 0 && !(compra_pendente && array_length(baralho[0]) > 0));
    draw_set_alpha(_pode_b ? 1 : 0.45);
    draw_set_color(_escuro);
    draw_roundrect_ext(_bx0 + 3, _by0 + 4, _bx1 + 3, _by1 + 4, 10, 10, false);   // sombra
    draw_set_color((_pode_b && botao_hover) ? make_color_rgb(116, 74, 44) : make_color_rgb(78, 48, 30));
    draw_roundrect_ext(_bx0, _by0, _bx1, _by1, 10, 10, false);
    draw_set_color(_creme);
    draw_roundrect_ext(_bx0, _by0, _bx1, _by1, 10, 10, true);
    if (_pode_b && sem_acoes) {                // nada para fazer: o botão chama atenção
        draw_set_alpha(0.3 + 0.7 * _pulso);
        draw_set_color(c_yellow);
        draw_roundrect_ext(_bx0 - 4, _by0 - 4, _bx1 + 4, _by1 + 4, 12, 12, true);
        draw_roundrect_ext(_bx0 - 5, _by0 - 5, _bx1 + 5, _by1 + 5, 13, 13, true);
        draw_set_alpha(1);
    }
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(_creme);
    draw_text_transformed(_bx0 + BOTAO_W / 2, _by0 + BOTAO_H / 2, "Encerrar turno", TXT_ESC, TXT_ESC, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
}

// ---------------- NÚMEROS FLUTUANTES ----------------
draw_set_halign(fa_center);
for (var _i = 0; _i < array_length(textos); _i++) {
    var _tx = textos[_i];
    draw_set_alpha(min(1, _tx.vida / 20));
    draw_set_color(_escuro);
    draw_text_transformed(_tx.x + 2, _tx.y + 2 - cam_y, _tx.txt, 2.4, 2.4, 0);
    draw_set_color(_tx.cor);
    draw_text_transformed(_tx.x, _tx.y - cam_y, _tx.txt, 2.4, 2.4, 0);
}
draw_set_alpha(1);
draw_set_halign(fa_left);

// ---------------- DICA AO PASSAR O MOUSE ----------------
var _dica = "";
var _pa = ativo[0];
if (_pa != noone && _pa.mostrar_abas && aba_hover_atual != -1) {
    switch (_pa.acoes[aba_hover_atual]) {
        case "bicada":
            _dica = "BICADA\nCausa " + string(dano_de(0, "bicada")) + " de dano.\n(1 + 1 para cada pintinho em campo)";
            break;
        case "botar_ovo":
            _dica = "BOTAR OVO\nSo com vida cheia e um espaco livre.\nCusta 1 HP (de graca na Fazenda). O ovo choca\nna sua proxima vez e vira um pintinho.";
            break;
        case "investida":
            _dica = "INVESTIDA\nCausa " + string(dano_de(0, "investida")) + " de dano.";
            if (_pa.habitat == terreno[0]) _dica += (turno - _pa.ultimo_escudo_atk >= 2) ? "\nNa Fazenda: este ataque da +1 escudo." : "\n(Escudo do ataque: so no proximo turno)";
            break;
        case "lama":
            _dica = "ROLAR NA LAMA\n+1 escudo. Maximo 3.\nCada escudo absorve 1 de dano.";
            break;
        case "chifrada":
            _dica = "CHIFRADA\nCausa " + string(dano_de(0, "chifrada")) + " de dano.\nSo alimentada (depois de Pastar). Gasta o pasto:\ndepois precisa pastar de novo.";
            if (!_pa.alimentada) _dica += "\n(Com fome: paste primeiro!)";
            break;
        case "pastar":
            _dica = "PASTAR\n+1 HP e a vaca fica alimentada:\nno proximo turno pode dar Chifrada OU leite.";
            break;
        case "dar_leite":
            _dica = "DAR LEITE\nColoca um Balde de Leite na sua mao.\nSo alimentada (depois de Pastar), com qualquer vida.\nGasta o pasto.";
            if (!_pa.alimentada) _dica += "\n(Com fome: paste primeiro!)";
            break;
        case "linguada":
            _dica = "LINGUADA\nCausa " + string(dano_de(0, "linguada")) + " de dano.";
            break;
        case "coaxar":
            _dica = "COAXAR\nChama 1 bicho para o apoio:\n50% mosca, 50% libelula.";
            break;
        case "bote":
            _dica = "BOTE\nMorde e envenena: o alvo perde 1 HP\nno inicio dos proximos 2 turnos dele.\nOvos e insetos morrem com a mordida.";
            if (dano_de(0, "bote") > 0) _dica += "\nEMBOSCADA: +" + string(dano_de(0, "bote")) + " de dano agora!";
            break;
        case "esconder":
            _dica = "ESCONDER-SE (so no Pantano)\nNao pode ser atacada ate a sua proxima vez.\nO proximo Bote vira EMBOSCADA: +1 de dano.";
            break;
        case "mordida":
            _dica = "MORDIDA\nCausa " + string(dano_de(0, "mordida")) + " de dano. O HP que tirar do animal\nvolta para ela (escudo, mosca, ovo e filhote nao contam).\nNo Pantano suga toda vez; fora dele, 1 vez a cada 2 turnos.\nAcima de 3 HP vira SOBREVIDA. Com 2 de sobrevida\nela EXPLODE: 6 de dano no inimigo (1 se ele\nestiver escondido) e morre.";
            if (_pa.habitat != terreno[0] && turno - _pa.ultimo_sugar < 2) _dica += "\n(Digerindo: esta mordida nao suga!)";
            break;
        case "dar_luz":
            _dica = "DAR A LUZ\nGasta 1 de vida (sobrevida primeiro) e coloca\num filhote (1 HP) no apoio: uma bolsa de sangue.\nCom 3 filhotes e a mae com sobrevida, no inicio\nda sua vez cada um suga 1 de sobrevida e se joga\nno inimigo: 2 de dano.";
            break;
        case "sugar":
            _dica = "SUGAR FILHOTES\nPrecisa de 3 filhotes no apoio.\nEla suga os 3 (eles morrem) e ganha 3 de sobrevida:\nEXPLODE na hora, 6 de dano no inimigo.";
            break;
        case "comer":
            _dica = "COMER\nClique num bicho seu do apoio.\nMosca: +1 HP. Libelula: +1 de dano no proximo ataque.";
            break;
        case "trufa":
            _dica = "FUCAR TRUFA  -  chance agora: " + string(chance_trufa(_pa.escudo)) + "%\n1 escudo = 25% | 2 = 50% | 3 = 100%\nAchou: 5 de dano na hora e gasta os escudos.\nNao achou: perde 1 escudo.";
            break;
    }
} else {
    var _carta = instance_position(mouse_x, mouse_y, obj_carta);
    if (_carta != noone && _carta.onde == "mao") _carta = noone;   // a mão usa o mao_hover
    if (mao_hover != -1 && mao_hover < array_length(mao[0])) _carta = mao[0][mao_hover];
    var _ovo = instance_position(mouse_x, mouse_y, obj_ovo);
    var _pinto = instance_position(mouse_x, mouse_y, obj_pintinho);
    var _inseto = instance_position(mouse_x, mouse_y, obj_inseto);
    var _filhote = instance_position(mouse_x, mouse_y, obj_filhote);
    if (_carta != noone && _carta.visible && !_carta.morrendo && _carta.e_item) {
        _dica = string_upper(_carta.nome) + "\n" + _carta.descricao;
        if (_carta.tipo == "terreno") {
            var _mot = motivo_terreno(0, _carta);
            _dica += (_mot == "") ? "\nPronto! Clique para montar o terreno do seu lado." : "\n(" + _mot + ")";
        } else if (fase == "jogador_acao") _dica += item_usado ? "\n(Voce ja usou 1 item neste turno)" : "\nClique para usar no seu animal.";
    } else if (_carta != noone && _carta.visible && !_carta.morrendo) {
        _dica = string_upper(_carta.nome) + "  (" + string(_carta.hp) + "/" + string(_carta.hp_max) + " HP";
        if (_carta.escudo_max > 0) _dica += ", " + string(_carta.escudo) + "/" + string(_carta.escudo_max) + " escudos";
        _dica += ")\n" + _carta.descricao;
        if (_carta.bonus_dano > 0) _dica += "\n(+" + string(_carta.bonus_dano) + " de dano no proximo ataque)";
        if (_carta.tipo == "vaca" && _carta.onde == "ativo") _dica += _carta.alimentada ? "\n(Alimentada: pode dar Chifrada ou leite)" : "\n(Com fome: precisa pastar)";
        if (_carta.mergulhado) _dica += (_carta.tipo == "cobra") ? "\n(Escondida: nao pode ser atacada)" : "\n(No brejo: nao pode ser atacado)";
        if (_carta.veneno > 0) _dica += "\n(Envenenado: -1 HP por mais " + string(_carta.veneno) + " turno(s))";
        if (_carta.tipo == "sanguessuga" && _carta.hp > _carta.hp_max) _dica += "\n(Sobrevida: " + string(_carta.hp - _carta.hp_max) + " de " + string(_carta.SOBREVIDA_MAX) + ". Com " + string(_carta.SOBREVIDA_MAX) + " ela explode!)";
    } else if (_ovo != noone && !_ovo.quebrando) {
        _dica = "OVO\n1 HP. Pode ser atacado.\nChoca na proxima vez do dono.";
    } else if (_inseto != noone && !_inseto.morrendo && !_inseto.fugindo) {
        if (_inseto.especie == "mosca") _dica = "MOSCA\n1 HP. Pode ser atacada.\nEntra na frente do sapo e segura 1 de dano.\n3 moscas: enxame de 1 de dano.";
        else _dica = "LIBELULA\n1 HP. Pode ser atacada.\n2 libelulas: enxame de 1 de dano. 3: 2 de dano.";
        if (_inseto.lado == 0 && fase == "jogador_acao" && ativo[0] != noone && ativo[0].tipo == "sapo") {
            _dica += (_inseto.especie == "mosca") ? "\nClique para comer: +1 HP (gratis)." : "\nClique para comer: +1 de dano no proximo ataque (gratis).";
        }
    } else if (_filhote != noone && !_filhote.morrendo && !_filhote.fugindo && _filhote.alvo == noone) {
        _dica = "FILHOTE DE SANGUESSUGA\n1 HP. Pode ser atacado. Bolsa de sangue da mae.\nCom o bando completo (3) e a mae com sobrevida,\nsuga 1 de sobrevida e se joga no inimigo (2 de dano).\nA mae tambem pode sugar os 3 para explodir.";
    } else if (_pinto != noone && !_pinto.fugindo) {
        _dica = "PINTINHO\nNao pode ser atacado.\n+1 de dano na Bicada da galinha.";
    } else if (point_in_rectangle(mouse_x, mouse_y, DECK_X - 4, DECK_Y - 8, DECK_X + 64 * DECK_ESC, DECK_Y + 88 * DECK_ESC)) {
        _dica = "SEU BARALHO: " + string(array_length(baralho[0])) + " carta(s)\nNa sua vez, clique para comprar a carta da rodada\n(1 por rodada, nao acumula; sem limite na mao).\nSem animal na mao, voce compra ate vir um.";
        if (compra_pendente) _dica += "\n(Carta desta rodada ainda nao comprada!)";
    } else if (point_in_rectangle(mouse_x, mouse_y, ter_x[0], ter_y[0], ter_x[0] + 64 * ter_esc[0], ter_y[0] + 88 * ter_esc[0])
            || point_in_rectangle(mouse_x, mouse_y, ter_x[1], ter_y[1], ter_x[1] + 64 * ter_esc[1], ter_y[1] + 88 * ter_esc[1])) {
        var _lt = point_in_rectangle(mouse_x, mouse_y, ter_x[1], ter_y[1], ter_x[1] + 64 * ter_esc[1], ter_y[1] + 88 * ter_esc[1]) ? 1 : 0;
        var _dono = (_lt == 0) ? "SEU TERRENO" : "TERRENO DO INIMIGO";
        if (terreno[_lt] == "nenhum") _dica = _dono + ": VAZIO\nJunte 3 pecas do mesmo terreno na mao\npara montar um terreno do seu lado.";
        else if (terreno[_lt] == "fazenda") _dica = _dono + ": FAZENDA (fartura)\nBUFF FIXO: animais da Fazenda recuperam\n1 HP no inicio de cada turno.\nGalinha: botar ovo nao custa HP.\nPorco: atacar da +1 escudo (a cada 2 turnos).\nLeite: tambem da +1 de dano no proximo ataque.";
        else _dica = _dono + ": PANTANO (exercito)\nBUFF FIXO (forca do bando): animais do Pantano\ncom 2+ criaturas no apoio dao +1 de dano.\nSapo: depois de agir mergulha no brejo\n(nao pode ser atacado) e no turno seguinte sai.\nO enxame so ataca quando ele sai do brejo.\nCobra: pode se esconder; o Bote ao sair\nvira emboscada (+1 de dano).\nSanguessuga: a Mordida suga toda vez.";
    } else {
        for (var _l = 0; _l < 2; _l++) {
            for (var _i = 0; _i < 3; _i++) {
                var _gx = centro_x + (_i - 1) * apoio_dx;
                if (gema[_l][_i] > 0 && point_in_rectangle(mouse_x, mouse_y, _gx - APOIO_R, apoio_y[_l] - APOIO_R, _gx + APOIO_R, apoio_y[_l] + APOIO_R)) {
                    _dica = "GEMA\nEspaco sujo: nao da para botar\novo aqui ate secar.";
                }
            }
        }
    }
}

if (_dica != "" && fase != "fim") {
    var _w = string_width(_dica) * TXT_ESC + 28;
    var _h = string_height(_dica) * TXT_ESC + 22;
    var _bx = min(mouse_x + 20, room_width - _w - 8);
    var _by = min(mouse_y - cam_y + 20, room_height - _h - 8);   // GUI = tela (desconta a câmera)
    draw_set_alpha(0.92);
    draw_set_color(_escuro);
    draw_roundrect_ext(_bx, _by, _bx + _w, _by + _h, 8, 8, false);
    draw_set_alpha(1);
    draw_set_color(_creme);
    draw_roundrect_ext(_bx, _by, _bx + _w, _by + _h, 8, 8, true);
    draw_set_color(c_white);
    draw_text_transformed(_bx + 14, _by + 11, _dica, TXT_ESC, TXT_ESC, 0);
}

// ---------------- CARA OU COROA ----------------
if (fase == "moeda") {
    var _mcx = room_width / 2;
    var _mcy = room_height / 2 - 40;
    draw_set_alpha(0.55);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    // moeda: gira (achatando no eixo x) e para mostrando o resultado
    var _face = "?";
    var _kx_m = 1;
    if (moeda_resultado != "") {
        _kx_m = (moeda_timer > 60) ? abs(cos(moeda_timer * 0.35)) : 1;
        _face = (moeda_timer > 60) ? (((moeda_timer div 9) mod 2 == 0) ? "cara" : "coroa") : moeda_resultado;
    }
    var _rx = max(2, 80 * _kx_m);
    draw_set_color(make_color_rgb(120, 84, 20));
    draw_ellipse(_mcx - _rx + 5, _mcy - 80 + 6, _mcx + _rx + 5, _mcy + 80 + 6, false);   // sombra/borda
    draw_set_color(make_color_rgb(235, 190, 70));
    draw_ellipse(_mcx - _rx, _mcy - 80, _mcx + _rx, _mcy + 80, false);
    draw_set_color(make_color_rgb(150, 105, 30));
    draw_ellipse(_mcx - _rx * 0.8, _mcy - 64, _mcx + _rx * 0.8, _mcy + 64, true);
    if (_kx_m > 0.5) draw_text_transformed(_mcx, _mcy, string_upper(_face), 2 * _kx_m, 2, 0);
    draw_set_color(_creme);
    if (moeda_resultado == "") {
        if (moeda_chamo) {
            draw_text_transformed(_mcx, _mcy - 140, "Cara ou coroa? Quem ganhar comeca", 2, 2, 0);
            for (var _i = 0; _i < 2; _i++) {
                var _bm = MOEDA_BTN[_i];
                var _hm = point_in_rectangle(mouse_x, mouse_y - cam_y, _bm[0], _bm[1], _bm[0] + _bm[2], _bm[1] + _bm[3]);
                draw_set_color(_escuro);
                draw_roundrect_ext(_bm[0] + 3, _bm[1] + 4, _bm[0] + _bm[2] + 3, _bm[1] + _bm[3] + 4, 10, 10, false);
                draw_set_color(_hm ? make_color_rgb(116, 74, 44) : make_color_rgb(78, 48, 30));
                draw_roundrect_ext(_bm[0], _bm[1], _bm[0] + _bm[2], _bm[1] + _bm[3], 10, 10, false);
                draw_set_color(_hm ? c_yellow : _creme);
                draw_roundrect_ext(_bm[0], _bm[1], _bm[0] + _bm[2], _bm[1] + _bm[3], 10, 10, true);
                draw_text_transformed(_bm[0] + _bm[2] / 2, _bm[1] + _bm[3] / 2, (_i == 0) ? "Cara" : "Coroa", 1.8, 1.8, 0);
            }
        } else {
            draw_text_transformed(_mcx, _mcy - 140, "Seu amigo esta escolhendo cara ou coroa...", 2, 2, 0);
        }
    } else {
        draw_text_transformed(_mcx, _mcy - 140, (moeda_chamo ? "Voce escolheu " : "Seu amigo escolheu ") + moeda_escolha, 2, 2, 0);
        if (moeda_timer <= 60) {
            draw_set_color((moeda_vencedor == 0) ? c_yellow : make_color_rgb(255, 120, 110));
            draw_text_transformed(_mcx, _mcy + 140, "Deu " + moeda_resultado + "! " + ((moeda_vencedor == 0) ? "Voce comeca" : (online ? "Seu amigo comeca" : "O inimigo comeca")), 2.2, 2.2, 0);
        }
    }
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// ---------------- FIM DE JOGO ----------------
if (fase == "fim") {
    draw_set_alpha(0.6);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _s = 5.5 + sin(t * 0.08) * 0.25;
    draw_set_color(vencedor == 0 ? c_yellow : make_color_rgb(255, 90, 90));
    var _titulo = desconectado ? "CONEXAO PERDIDA" : (vencedor == 0 ? "VOCE VENCEU!" : "VOCE PERDEU!");
    draw_text_transformed(room_width / 2, room_height / 2 - 40, _titulo, _s, _s, 0);
    draw_set_color(c_white);
    draw_text_transformed(room_width / 2, room_height / 2 + 70, desconectado ? "Seu amigo saiu da partida. Clique para voltar ao menu" : "Clique para voltar ao menu", 1.6, 1.6, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
