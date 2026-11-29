/// obj_jogo - Step
t += 1;

// o amigo saiu no meio da partida
if (desconectado && fase != "fim") {
    fase = "fim";
    vencedor = 0;
    mensagem = "Seu amigo desconectou";
}

// ---------------- CÂMERA: OLHAR PARA A MÃO ----------------
// Descer o mouse "abaixa a cabeça": a câmera desce e a mão abre maior.
var _mouse_tela = mouse_y - cam_y;          // altura do mouse na tela
if (mao_aberta) {
    if (_mouse_tela < 500 && fase != "jogador_escolhe_ativo") mao_aberta = false;
} else if (_mouse_tela > 640 || (fase == "jogador_escolhe_ativo" && espera <= 0)) {
    mao_aberta = true;
}
cam_y = lerp(cam_y, mao_aberta ? CAM_DESCE : 0, 0.15);
// tremor da explosão
var _tx0 = 0;
var _ty0 = 0;
if (tremor > 0) {
    tremor -= 1;
    _tx0 = irandom_range(-5, 5) * (tremor / 26);
    _ty0 = irandom_range(-4, 4) * (tremor / 26);
}
camera_set_view_pos(cam, round(_tx0), round(cam_y + _ty0));

// ---------------- POSIÇÃO DAS CARTAS ----------------
// Mão do jogador em leque, "segurada" pela borda de baixo da tela
var _n = array_length(mao[0]);
var _esc    = mao_aberta ? MAO_ESC_ABERTA : MAO_ESC;
var _esc_h  = _esc + 0.25;                                     // carta sob o mouse fica maior
var _pe_y0  = mao_aberta ? MAO_PE_Y_ABERTA : MAO_PE_Y;
var _ang    = mao_aberta ? 4 : 7;
var _espaco = mao_aberta ? MAO_ESPACO_ABERTA : MAO_ESPACO;
if (_n > 1) _espaco = min(_espaco, (mao_aberta ? 1000 : 760) / (_n - 1));   // cabe na tela
var _meia = 32 * _esc;
var _antes = mao_hover;
mao_hover = -1;
// a carta que já estava levantada tem prioridade (ela está por cima das outras)
if (_antes != -1 && _antes < _n) {
    var _ax0 = centro_x + (_antes - (_n - 1) / 2) * _espaco;
    if (point_in_rectangle(mouse_x, mouse_y, _ax0 - 32 * _esc_h, _pe_y0 - 30 - 88 * _esc_h, _ax0 + 32 * _esc_h, _pe_y0 + 20)) mao_hover = _antes;
}
if (mao_hover == -1) {
    for (var _i = _n - 1; _i >= 0; _i--) {   // da direita (por cima) pra esquerda
        var _rel = _i - (_n - 1) / 2;
        var _pe_x = centro_x + _rel * _espaco;
        if (point_in_rectangle(mouse_x, mouse_y, _pe_x - _meia, _pe_y0 - 88 * _esc - 12, _pe_x + _meia, _pe_y0 + 20)) {
            mao_hover = _i;
            break;
        }
    }
}
for (var _i = 0; _i < _n; _i++) {
    var _c = mao[0][_i];
    var _rel = _i - (_n - 1) / 2;
    var _pe_x = centro_x + _rel * _espaco;
    var _pe_y = _pe_y0 + _rel * _rel * 5;    // as das pontas ficam mais baixas (arco)
    var _e = _esc;
    _c.angulo_alvo = -_rel * _ang;             // inclina pra fora do centro
    _c.elevacao = 2;
    _c.depth = -10 - _i;
    _c.hover = (_i == mao_hover);
    if (_c.hover) {                           // levanta, endireita e cresce
        _pe_y = _pe_y0 - 30;
        _e = _esc_h;
        _c.angulo_alvo = 0;
        _c.elevacao = 14;
        _c.depth = -60;
    }
    _c.escala_alvo = _e;
    _c.alvo_x = _pe_x - 32 * _e;
    _c.alvo_y = _pe_y - 88 * _e;
    _c.destaque = -1;
    if (espera <= 0) {
        if (fase == "jogador_escolhe_ativo" && !_c.e_item) _c.destaque = c_yellow;
        // item que dá para usar agora (animal ferido, ou na Fazenda o leite dá +1 de dano)
        if (_c.e_item && _c.tipo == "leite" && fase == "jogador_acao" && !item_usado && ativo[0] != noone
            && (ativo[0].hp < ativo[0].hp_max || terreno_atual == "fazenda")) {
            _c.destaque = make_color_rgb(120, 200, 255);
        }
        // carta de terreno liberada
        if (_c.tipo == "terreno" && fase == "jogador_acao" && pode_trocar_terreno(0, _c)) {
            _c.destaque = make_color_rgb(120, 230, 120);
        }
    }
}

// Cartas em campo
for (var _l = 0; _l < 2; _l++) {
    var _a = ativo[_l];
    if (_a == noone) continue;
    _a.escala_alvo = ESC_ATIVO;
    _a.alvo_x = ativo_x;
    _a.alvo_y = ativo_y[_l];
    _a.dano_atual = dano_de(_l, _a.acoes[0]);
    _a.destaque = (_l == 1 && fase == "jogador_alvo" && !_a.mergulhado) ? make_color_rgb(255, 80, 80) : -1;
}

// Abas de ação da carta do jogador
aba_hover_atual = -1;
var _pa = ativo[0];
if (_pa != noone) {
    _pa.mostrar_abas = (fase == "jogador_acao" || fase == "jogador_alvo") && espera <= 0;
    var _na = array_length(_pa.acoes);
    for (var _i = 0; _i < _na; _i++) {
        var _ac = _pa.acoes[_i];
        _pa.aba_off[_i]    = !pode_usar(0, _ac);
        _pa.aba_num[_i]    = numero_acao(0, _ac);
        _pa.aba_brilho[_i] = (_ac == "trufa" && chance_trufa(_pa.escudo) >= 100) || (e_ataque(_ac) && _pa.bonus_dano > 0);
    }
    if (_pa.mostrar_abas) {
        for (var _i = 0; _i < _na; _i++) {
            var _tx = _pa.x + 64 * _pa.escala;              // parte visível da aba
            var _ty = _pa.y + (18 + 23 * _i) * _pa.escala;
            if (point_in_rectangle(mouse_x, mouse_y, _tx, _ty, _tx + 14 * _pa.escala, _ty + 20 * _pa.escala)) {
                aba_hover_atual = _i;
            }
        }
    }
    _pa.aba_hover = aba_hover_atual;
    _pa.aba_selecionada = (fase == "jogador_alvo") ? array_get_index(_pa.acoes, acao_pendente) : -1;
}

// botão de encerrar o turno: pisca quando nenhuma ação pode ser usada
botao_hover = point_in_rectangle(mouse_x, mouse_y, BOTAO_X, BOTAO_Y, BOTAO_X + BOTAO_W, BOTAO_Y + BOTAO_H);
sem_acoes = false;
if (_pa != noone && fase == "jogador_acao") {
    sem_acoes = true;
    for (var _i = 0; _i < array_length(_pa.acoes); _i++) if (pode_usar(0, _pa.acoes[_i])) sem_acoes = false;
}

// ---------------- ANIMAÇÕES EM ANDAMENTO ----------------
if (impacto_timer > 0) {
    impacto_timer -= 1;
    if (impacto_timer == 0) aplicar_impacto();
}
if (enxame_timer > 0) {
    enxame_timer -= 1;
    if (enxame_timer == 0) disparar_enxame();
}
if (terreno_anim > 0) terreno_anim -= 1;
if (explosao_fx > 0) explosao_fx -= 1;
if (explosao_timer > 0) {
    explosao_timer -= 1;
    if (explosao_timer == 0) explodir();
}

for (var _i = array_length(textos) - 1; _i >= 0; _i--) {
    textos[_i].vida -= 1;
    textos[_i].y -= 0.8;
    if (textos[_i].vida <= 0) array_delete(textos, _i, 1);
}

if (espera > 0) {
    espera -= 1;
    exit;
}
if (explosao_timer > 0 || filhote_ocupado()) exit;   // espera a explosão / os filhotes

if (vencedor != -1 && fase != "fim") {
    fase = "fim";
    mensagem = (vencedor == 0) ? "Voce venceu!" : "Voce perdeu!";
}

var _clique = mouse_check_button_pressed(mb_left);

// ---------------- FASES DO TURNO ----------------
switch (fase) {

    case "inicio_jogo":
        if (!online) colocar_ativo(1, escolher_animal_ia());   // a CPU já mostra o animal dela
        fase = "inicio_turno";
        espera = 30;
        break;

    case "inicio_turno":
        turno += 1;
        avisar("--- Turno " + string(turno) + " ---");
        // nova rodada: cada um compra 1 carta
        if (turno > 1) {
            comprar(0, false);
            comprar(1, false);
        }
        if (enraizado > 0) enraizado -= 1;
        // gema seca
        for (var _l = 0; _l < 2; _l++) {
            for (var _i = 0; _i < 3; _i++) {
                if (gema[_l][_i] > 0) gema[_l][_i] -= 1;
            }
        }
        // habitat: animal no seu terreno recupera 1 HP
        for (var _l = 0; _l < 2; _l++) {
            var _h = ativo[_l];
            // galinha cura sempre; porco só quando está com 1 de HP
            if (_h != noone && _h.habitat == terreno_atual && _h.hp < _h.hp_max
                && (_h.cura_habitat == "sempre" || (_h.cura_habitat == "hp1" && _h.hp == 1))) {
                _h.hp += 1;
                _h.anim_wave = 24;
                _h.anim_squash = 14;
                flutuar(_h.x + 32 * _h.escala, _h.y + 10, "+1", c_lime);
            }
        }
        fase = (primeiro == 0) ? "inicio_jogador" : "inicio_inimigo";
        espera = 30;
        break;

    case "inicio_jogador":
        item_usado = false;
        var _env0 = aplicar_veneno(0);   // veneno age no início da sua vez
        sair_do_brejo(0);
        if (chocar_ovos(0) > 0) espera = 25;
        if (_env0) espera = max(espera, 30);
        espera = max(espera, alimentar_filhotes(0));   // filhotes de sanguessuga com fome
        if (ativo[0] == noone) {
            if (compra_emergencia(0) > 0) espera = max(espera, 30);
            fase = "jogador_escolhe_ativo";
            mensagem = "Escolha um animal da sua mao";
        } else {
            fase = "jogador_acao";
            mensagem = "Sua vez: escolha uma acao nas abas da carta";
        }
        break;

    case "jogador_escolhe_ativo":
        if (_clique) {
            for (var _i = 0; _i < array_length(mao[0]); _i++) {
                var _m = mao[0][_i];
                if (_m.hover && !_m.e_item) {
                    enviar({ t: "colocar", i: _i });
                    colocar_ativo(0, _m);
                    fase = "jogador_acao";
                    mensagem = "Sua vez: escolha uma acao nas abas da carta";
                    espera = 20;
                    break;
                }
            }
        }
        break;

    case "jogador_acao":
        // encerrar o turno sem agir (ex.: cobra contra cobra escondida)
        if (_clique && botao_hover) {
            avisar("Voce encerrou o turno");
            enviar({ t: "passar" });
            fase = proxima_fase(0);
            espera = 20;
            break;
        }
        // o animal caiu antes de agir (ex.: explosão da sanguessuga ao entrar): escolhe outro
        if (ativo[0] == noone) {
            fase = "jogador_escolhe_ativo";
            mensagem = "Escolha um animal da sua mao";
            break;
        }
        if (sem_acoes && mensagem == "Sua vez: escolha uma acao nas abas da carta") mensagem = "Nenhuma acao disponivel: encerre o turno";
        // carta da mão: item (leite) ou terreno. Não gasta a ação.
        if (_clique && mao_hover != -1 && mao_hover < array_length(mao[0]) && mao[0][mao_hover].e_item) {
            var _it = mao[0][mao_hover];
            if (_it.tipo == "terreno") {
                if (pode_trocar_terreno(0, _it)) {
                    enviar({ t: "item", i: mao_hover });
                    trocar_terreno(0, _it);
                }
                else avisar(motivo_terreno(0, _it));
            } else {
                if (item_usado) avisar("Voce ja usou 1 item neste turno");
                else {
                    enviar({ t: "item", i: mao_hover });
                    usar_item(0, _it);
                }
            }
            break;
        }
        // sapo come insetos de graça (quantos quiser, antes de agir)
        if (_clique && ativo[0] != noone && ativo[0].tipo == "sapo") {
            var _comeu = false;
            var _meus_i = insetos_de(0, "");
            for (var _i = 0; _i < array_length(_meus_i); _i++) {
                var _b = _meus_i[_i];
                if (point_in_rectangle(mouse_x, mouse_y, _b.x - 34, _b.y - 34, _b.x + 34, _b.y + 34)) {
                    enviar({ t: "comer", s: _b.slot });
                    executar(0, "comer", _b);
                    _comeu = true;
                    break;
                }
            }
            if (_comeu) break;
        }
        if (_clique && aba_hover_atual != -1) {
            var _acao = ativo[0].acoes[aba_hover_atual];
            if (!pode_usar(0, _acao)) {
                avisar(motivo_bloqueio(_acao));
            } else if (e_ataque(_acao)) {
                if (array_length(alvos_extra_de(1)) > 0 || !ativo_alvejavel(1)) {
                    acao_pendente = _acao;
                    fase = "jogador_alvo";
                    mensagem = "Escolha o alvo (botao direito cancela)";
                } else {
                    jogar_acao(_acao, ativo[1]);
                    fase = proxima_fase(0);
                    espera = 50 + pos_acao(0);
                }
            } else {
                jogar_acao(_acao, noone);
                fase = proxima_fase(0);
                espera = 45 + pos_acao(0);
            }
        }
        break;

    case "jogador_alvo":
        if (mouse_check_button_pressed(mb_right)) {
            fase = "jogador_acao";
            mensagem = "Sua vez: escolha uma acao nas abas da carta";
            break;
        }
        if (_clique) {
            var _alvo = noone;
            if (ativo_alvejavel(1) && ativo[1].hover) _alvo = ativo[1];
            var _extras = alvos_extra_de(1);
            for (var _i = 0; _i < array_length(_extras); _i++) {
                var _ov = _extras[_i];
                if (point_in_rectangle(mouse_x, mouse_y, _ov.x - 34, _ov.y - 34, _ov.x + 34, _ov.y + 34)) _alvo = _ov;
            }
            if (_alvo != noone) {
                jogar_acao(acao_pendente, _alvo);
                fase = proxima_fase(0);
                espera = 50 + pos_acao(0);
            }
        }
        break;

    case "inicio_inimigo":
        var _env1 = aplicar_veneno(1);   // veneno age no início da vez do inimigo
        var _chocou = chocar_ovos(1);
        if (ativo[1] == noone) {
            compra_emergencia(1);
            var _an1 = animais_na_mao(1);
            if (array_length(_an1) == 0) {
                vencedor = 0;
                break;
            }
            if (!online) {   // online: o amigo escolhe o animal dele
                colocar_ativo(1, escolher_animal_ia());
                espera = 40;
            }
        } else {
            espera = (_chocou > 0) ? 45 : 30;
            sair_do_brejo(1);
            espera = max(espera, alimentar_filhotes(1));
        }
        if (_env1) espera = max(espera, 40);
        fase = online ? "remoto" : "inimigo_item";
        mensagem = online ? "Vez do seu amigo..." : "Vez do inimigo...";
        break;

    case "inimigo_item":
        if (ativo[1] == noone) {   // o animal caiu ao entrar (explosão): coloca outro
            fase = "inicio_inimigo";
            break;
        }
        // IA: decide a ação primeiro; usa leite se estiver ferida ou se vai atacar na Fazenda (+1 de dano)
        fase = "inimigo_acao";
        item_usado = false;
        acao_ia = escolher_acao_ia();
        var _ai = ativo[1];
        // troca de terreno: usa assim que liberar, se tiver o terreno do animal dela em campo
        for (var _i = 0; _i < array_length(mao[1]); _i++) {
            if (mao[1][_i].tipo == "terreno" && ia_quer_terreno(mao[1][_i])) {
                trocar_terreno(1, mao[1][_i]);
                espera = 45;
                break;
            }
        }
        if (item_usado) break;
        // sapo inimigo come de graça: moscas enquanto estiver ferido, e uma libélula sozinha antes da Linguada
        if (_ai != noone && _ai.tipo == "sapo") {
            var _comeu_ia = 0;
            var _ms = insetos_de(1, "mosca");
            for (var _i = 0; _i < array_length(_ms) && _ai.hp < _ai.hp_max; _i++) {
                executar(1, "comer", _ms[_i]);
                _comeu_ia++;
            }
            var _ls = insetos_de(1, "libelula");
            if (array_length(_ls) == 1 && acao_ia == "linguada") {
                executar(1, "comer", _ls[0]);
                _comeu_ia++;
            }
            if (_comeu_ia > 0) espera = 30;
        }
        var _quer_leite = (DIFICULDADE == 0) ? (_ai != noone && _ai.hp <= 1)
                        : (_ai != noone && (_ai.hp < _ai.hp_max || (e_ataque(acao_ia) && terreno_atual == "fazenda")));
        if (_quer_leite) {
            for (var _i = 0; _i < array_length(mao[1]); _i++) {
                if (mao[1][_i].e_item && mao[1][_i].tipo == "leite") {
                    usar_item(1, mao[1][_i]);
                    espera = 35;
                    break;
                }
            }
        }
        break;

    case "inimigo_acao":
        // A IA escolhe a ação pelo animal (ver escolher_acao_ia no Create).
        // Ataques miram o seu animal; se houver alvos no apoio, 40% de chance de mirar neles.
        var _acao_ia = acao_ia;
        var _alvo_ia = ativo_alvejavel(0) ? ativo[0] : noone;
        if (e_ataque(_acao_ia)) _alvo_ia = escolher_alvo_ia(_acao_ia);
        if (_acao_ia == "comer") {
            var _ai_m = insetos_de(1, "mosca");
            var _ai_l = insetos_de(1, "libelula");
            _alvo_ia = noone;
            if (array_length(_ai_m) > 0 && (ativo[1].hp < ativo[1].hp_max || array_length(_ai_l) == 0)) _alvo_ia = _ai_m[0];
            else if (array_length(_ai_l) > 0) _alvo_ia = _ai_l[0];
        }
        if (_acao_ia != "" && ((!e_ataque(_acao_ia) && _acao_ia != "comer") || _alvo_ia != noone)) {
            executar(1, _acao_ia, _alvo_ia);
            espera = 50 + pos_acao(1);
        }
        fase = proxima_fase(1);
        break;

    case "remoto":
        // online: repete a próxima jogada do amigo (uma por vez, esperando as animações)
        if (array_length(fila_rede) > 0) {
            var _msg = fila_rede[0];
            array_delete(fila_rede, 0, 1);
            processar_remoto(_msg);
        }
        break;

    case "fim":
        if (_clique) room_restart();
        break;
}
