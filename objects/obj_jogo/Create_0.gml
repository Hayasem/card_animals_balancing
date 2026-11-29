/// obj_jogo - Create
// Controla o tabuleiro, os turnos e as regras do jogo.
// Lado 0 = jogador | Lado 1 = inimigo

display_set_gui_size(room_width, room_height);
randomize();
depth = 50;  // entre o fundo da sala (100) e as cartas (0): o tabuleiro fica atrás das cartas

// ---------------- LAYOUT ----------------
ESC_ATIVO = 2;       // escala da carta em campo
centro_x  = 682;     // centro do feltro da mesa (a mesa é desenhada em 2x)

// mão em leque: as cartas giram em volta do "pé", que fica abaixo da tela
MAO_ESC    = 1.9;    // escala das cartas na mão (mão baixada)
MAO_PE_Y   = 836;    // altura do pé das cartas (abaixo da tela = cartas "seguradas")
MAO_ESPACO = 86;     // distância entre as cartas
// mão aberta (mouse lá embaixo): câmera desce, cartas maiores e mais espaçadas
MAO_ESC_ABERTA    = 2.3;
MAO_PE_Y_ABERTA   = 904;
MAO_ESPACO_ABERTA = 140;
CAM_DESCE         = 150;   // quanto a câmera desce para olhar a mão
mao_hover  = -1;     // índice da carta da mão sob o mouse
mao_aberta = false;

// câmera: permite "abaixar a cabeça" para olhar a mão
view_enabled = true;
view_visible[0] = true;
view_wport[0] = room_width;
view_hport[0] = room_height;
cam = camera_create_view(0, 0, room_width, room_height);
view_set_camera(0, cam);
cam_y = 0;

ativo_x  = centro_x - (64 * ESC_ATIVO) div 2;
ativo_y  = [300, 92];    // [jogador, inimigo] canto superior da carta ativa
apoio_y  = [522, 46];    // [jogador, inimigo] centro dos 3 espaços de apoio
apoio_dx = 84;           // distância entre os espaços de apoio

terreno_x = 1040;        // espaço de destaque do terreno, à direita da mesa
terreno_y = 280;

// botão de encerrar o turno (embaixo do terreno)
BOTAO_X = terreno_x + 4;
BOTAO_Y = terreno_y + 196;
BOTAO_W = 120;
BOTAO_H = 40;
botao_hover = false;
sem_acoes = false;       // nenhuma aba pode ser usada: o botão pisca

velas = [[428, 82], [1248, 62]];   // pé da chama de cada vela (para a luz animada)
terreno_atual = "nenhum";   // a partida começa sem terreno: ninguém joga em casa

// ---------------- ESTADO ----------------
turno    = 0;
fase     = "inicio_jogo";
espera   = 0;            // frames esperando animações antes de seguir
vencedor = -1;
mensagem = "";
historico = [];
aba_hover_atual = -1;
t = 0;

ativo = [noone, noone];
apoio = [[noone, noone, noone], [noone, noone, noone]];
gema  = [[0, 0, 0], [0, 0, 0]];   // turnos restantes de gema em cada espaço
mao   = [[], []];

acao_pendente = "";      // ação de ataque esperando o jogador escolher o alvo

// nomes das ações para as mensagens
NOMES = {
    bicada: "Bicada",
    botar_ovo: "Botar ovo",
    investida: "Investida",
    lama: "Rolar na lama",
    trufa: "Fucar trufa",
    chifrada: "Chifrada",
    pastar: "Pastar",
    dar_leite: "Dar leite",
    linguada: "Linguada",
    coaxar: "Coaxar",
    comer: "Comer",
    bote: "Bote",
    esconder: "Esconder-se",
    mordida: "Mordida",
    dar_luz: "Dar a luz"
};
impacto_veneno = false;  // o ataque em andamento envenena (Bote da cobra)
item_usado = false;      // 1 item por turno, antes de agir

// troca de terreno
perdas = [0, 0];                 // animais perdidos por lado (libera a carta de terreno com 2)
terreno_usado = [false, false];  // cada lado troca o terreno só 1 vez por partida
enraizado = 0;                   // turnos em que o terreno atual não pode ser trocado
terreno_anim = 0;                // animação de virar a carta de terreno
terreno_anterior = "nenhum";

// enxame do sapo (ataca depois da ação, com um pequeno atraso)
enxame_timer = 0;
enxame_lado  = 0;
enxame_dano  = 0;
acao_ia = "";            // ação que a IA escolheu neste turno

// Ataque em andamento: o dano entra no meio da animação do bote
impacto_timer = 0;
impacto_alvo  = noone;
impacto_dano  = 0;
impacto_atacante = noone;   // quem atacou (a sanguessuga suga o HP que tirou)
impacto_suga  = false;

// explosão da sanguessuga
explosao_timer = 0;      // contagem até estourar
explosao_lado  = 0;
explosao_fx    = 0;      // anel vermelho na tela
explosao_x     = 0;
explosao_y     = 0;
tremor         = 0;      // câmera treme
ultimo_filhote = [-10, -10];   // turno em que nasceu o último filhote de cada lado (pausa de 1 turno)

textos = [];   // números flutuantes (+1, -2...)

// ---------------- MODO DE JOGO ----------------
// O menu define global.modo: "cpu", "host" (anfitrião) ou "cliente" (convidado).
if (!variable_global_exists("modo")) global.modo = "cpu";
if (!variable_global_exists("dificuldade")) global.dificuldade = 1;
modo = global.modo;
online = (modo != "cpu");
DIFICULDADE = global.dificuldade;      // 0 fácil, 1 normal, 2 difícil (só contra a CPU)
// Cada máquina se vê como lado 0 (embaixo). O anfitrião age primeiro em cada rodada,
// então para o convidado quem começa é o lado 1 (o anfitrião).
primeiro = (modo == "cliente") ? 1 : 0;
fila_rede = [];          // jogadas do amigo esperando a vez de serem repetidas
desconectado = false;
forcar_sorte = undefined;   // resultado de sorte que veio do amigo (Coaxar, trufa)
ultima_sorte = undefined;   // resultado de sorte da última ação local (vai na mensagem)

// IA difícil: bônus de confronto [animal do jogador] -> {animal da CPU: nota}
MATCHUP = {
    porco:       { vaca: 2, cobra: 2, galinha: 1 },
    galinha:     { vaca: 2, cobra: 1, sanguessuga: -2 },
    vaca:        { porco: 2, cobra: 1 },
    sapo:        { vaca: 1, cobra: 1 },
    cobra:       { sanguessuga: 1, vaca: 1 },
    sanguessuga: { vaca: 2, cobra: 2 }
};

// ---------------- BARALHO ----------------
// Cada lado: os 6 animais + as 2 cartas de terreno, embaralhados (Fisher-Yates: toda ordem tem a mesma chance).
// A mão começa com 3 cartas e cada um compra 1 por rodada (máximo 6 na mão).
MAO_INICIAL = 3;
MAO_MAX     = 6;
DECK_X = 1236;            // monte do jogador, à direita da mesa
DECK_Y = 540;
DECK_INI_X = 260;         // monte do inimigo, ao lado da mão dele
DECK_INI_Y = 34;
baralho = [[], []];
for (var _l = 0; _l < 2; _l++) {
    var _b = [];
    var _animais = [obj_galinha, obj_porco, obj_vaca, obj_sapo, obj_cobra, obj_sanguessuga];
    for (var _k = 0; _k < array_length(_animais); _k++) array_push(_b, { obj: _animais[_k], terreno: "" });
    array_push(_b, { obj: obj_carta_terreno, terreno: "fazenda" });
    array_push(_b, { obj: obj_carta_terreno, terreno: "pantano" });
    for (var _i = array_length(_b) - 1; _i > 0; _i--) {
        var _j = irandom(_i);
        var _tmp = _b[_i];
        _b[_i] = _b[_j];
        _b[_j] = _tmp;
    }
    baralho[_l] = _b;
}

// ---------------- REGRAS ----------------
// (funções usadas tanto pelo jogador quanto pela IA)

avisar = function(_txt) {
    mensagem = _txt;
    array_insert(historico, 0, _txt);
    if (array_length(historico) > 6) array_resize(historico, 6);
};

flutuar = function(_x, _y, _txt, _cor) {
    array_push(textos, { x: _x, y: _y, txt: _txt, cor: _cor, vida: 50 });
};

quem = function(_l) {
    var _a = ativo[_l];
    if (_a == noone) return (_l == 0) ? "Seu animal" : "Animal inimigo";
    var _fem = (_a.genero == "a");
    if (_l == 0) return (_fem ? "Sua " : "Seu ") + string_lower(_a.nome);
    return _a.nome + (_fem ? " inimiga" : " inimigo");
};

contar_pintinhos = function(_l) {
    var _n = 0;
    for (var _i = 0; _i < 3; _i++) {
        var _o = apoio[_l][_i];
        if (_o != noone && _o.object_index == obj_pintinho) _n++;
    }
    return _n;
};

ovos_de = function(_l) {
    var _lista = [];
    for (var _i = 0; _i < 3; _i++) {
        var _o = apoio[_l][_i];
        if (_o != noone && _o.object_index == obj_ovo) array_push(_lista, _o);
    }
    return _lista;
};

filhotes_de = function(_l) {
    var _lista = [];
    for (var _i = 0; _i < 3; _i++) {
        var _o = apoio[_l][_i];
        if (_o != noone && _o.object_index == obj_filhote) array_push(_lista, _o);
    }
    return _lista;
};

// Primeiro espaço de apoio sem ovo, sem pintinho e sem gema (-1 se não tiver)
slot_livre = function(_l) {
    for (var _i = 0; _i < 3; _i++) {
        if (apoio[_l][_i] == noone && gema[_l][_i] == 0) return _i;
    }
    return -1;
};

// só os animais da mão (os itens não contam para escolher quem entra em campo)
animais_na_mao = function(_l) {
    var _lista = [];
    for (var _i = 0; _i < array_length(mao[_l]); _i++) {
        if (!mao[_l][_i].e_item) array_push(_lista, mao[_l][_i]);
    }
    return _lista;
};

// ---------------- BARALHO: COMPRAR ----------------
// compra a carta do topo. _forcar ignora o limite da mão (compra de emergência)
comprar = function(_l, _forcar) {
    if (array_length(baralho[_l]) == 0) return noone;
    if (!_forcar && array_length(mao[_l]) >= MAO_MAX) {
        avisar((_l == 0) ? "Mao cheia: voce nao comprou" : "Mao do inimigo cheia: ele nao comprou");
        return noone;
    }
    var _e = baralho[_l][0];
    array_delete(baralho[_l], 0, 1);
    var _c = instance_create_depth(DECK_X, DECK_Y, -10, _e.obj);
    _c.lado = _l;
    _c.escala = 1.2;
    _c.escala_alvo = 1.2;
    if (_e.obj == obj_carta_terreno) {
        _c.terreno  = _e.terreno;
        _c.nome     = (_e.terreno == "pantano") ? "Terreno: Pantano" : "Terreno: Fazenda";
        _c.spr_item = (_e.terreno == "pantano") ? spr_terreno_pantano : spr_terreno_fazenda;
    }
    if (_l == 1) {
        _c.visible = false;
        _c.x = DECK_INI_X;
        _c.y = -300;
    }
    array_push(mao[_l], _c);
    return _c;
};

// ainda tem animal para jogar (na mão ou no baralho)?
restam_animais = function(_l) {
    if (array_length(animais_na_mao(_l)) > 0) return true;
    for (var _i = 0; _i < array_length(baralho[_l]); _i++) {
        if (baralho[_l][_i].obj != obj_carta_terreno) return true;
    }
    return false;
};

// sem animal na mão para entrar em campo: compra até vir um. Devolve quantas comprou.
compra_emergencia = function(_l) {
    var _n = 0;
    while (array_length(animais_na_mao(_l)) == 0 && array_length(baralho[_l]) > 0) {
        comprar(_l, true);
        _n++;
    }
    if (_n > 0) avisar(((_l == 0) ? "Compra de emergencia: " : "Inimigo fez compra de emergencia: ") + string(_n) + " carta(s)");
    return _n;
};

// ---------------- AÇÕES ----------------
e_ataque = function(_acao) {
    return (_acao == "bicada" || _acao == "investida" || _acao == "trufa" || _acao == "chifrada" || _acao == "linguada" || _acao == "bote" || _acao == "mordida");
};

// chance da trufa (%) pela quantidade de escudos
chance_trufa = function(_escudos) {
    if (_escudos >= 3) return 100;
    if (_escudos == 2) return 50;
    if (_escudos == 1) return 25;
    return 0;
};

dano_de = function(_l, _acao) {
    var _a = ativo[_l];
    switch (_acao) {
        case "bicada":    return _a.dano_base + contar_pintinhos(_l) + _a.bonus_dano;
        case "investida": return _a.dano_base + _a.bonus_dano;
        case "chifrada":  return _a.dano_base + _a.bonus_dano;
        case "linguada":  return _a.dano_base + _a.bonus_dano;
        case "mordida":   return _a.dano_base + _a.bonus_dano;
        case "bote":      // o Bote não dá dano na hora (o dano vem do veneno); emboscada no Pântano: +1
            return _a.dano_base + _a.bonus_dano + ((_a.saiu_do_brejo && _a.habitat == terreno_atual) ? 1 : 0);
        case "trufa":     return 5 + _a.bonus_dano;
    }
    return 0;
};

// número mostrado na aba (-1 = nenhum)
numero_acao = function(_l, _acao) {
    if (e_ataque(_acao)) {
        var _d = dano_de(_l, _acao);
        return (_d > 0) ? _d : -1;   // 0 de dano: não mostra número
    }
    return -1;
};

// moscas e libélulas do lado _l ("" = as duas)
insetos_de = function(_l, _esp) {
    var _lista = [];
    for (var _i = 0; _i < 3; _i++) {
        var _o = apoio[_l][_i];
        if (_o != noone && _o.object_index == obj_inseto && (_esp == "" || _o.especie == _esp)) array_push(_lista, _o);
    }
    return _lista;
};

// o animal em campo pode ser atacado? (sapo no brejo não pode)
ativo_alvejavel = function(_l) {
    return (ativo[_l] != noone && !ativo[_l].mergulhado);
};

// alvos do apoio que podem ser atacados: ovos, moscas, libélulas e filhotes
alvos_extra_de = function(_l) {
    var _lista = ovos_de(_l);
    var _ins = insetos_de(_l, "");
    for (var _i = 0; _i < array_length(_ins); _i++) array_push(_lista, _ins[_i]);
    var _fil = filhotes_de(_l);
    for (var _i = 0; _i < array_length(_fil); _i++) array_push(_lista, _fil[_i]);
    return _lista;
};

tem_alvo = function(_l) {
    return (ativo_alvejavel(1 - _l) || array_length(alvos_extra_de(1 - _l)) > 0);
};

pode_usar = function(_l, _acao) {
    var _a = ativo[_l];
    if (_a == noone) return false;
    switch (_acao) {
        case "bicada":
        case "investida":
        case "linguada":
        case "bote":
        case "mordida":   return tem_alvo(_l);
        case "dar_luz":   return (slot_livre(_l) != -1 && filhote_liberado(_l));
        case "esconder":  return (terreno_atual == "pantano" && !_a.mergulhado && !_a.saiu_do_brejo);
        case "coaxar":    return (slot_livre(_l) != -1);
        case "comer":     return (array_length(insetos_de(_l, "")) > 0);
        case "botar_ovo": return (_a.hp == _a.hp_max && slot_livre(_l) != -1);
        case "lama":      return (_a.escudo < _a.escudo_max);
        case "trufa":     return (_a.escudo >= 1 && tem_alvo(_l));
        case "chifrada":  return (tem_alvo(_l) && _a.ultimo_chifrada != turno - 1);   // cansada?
        case "pastar":    return (_a.hp < _a.hp_max);
        case "dar_leite": return array_length(mao[_l]) < MAO_MAX && ((_a.habitat == terreno_atual) ? (_a.hp >= 2) : (_a.hp == _a.hp_max));   // na Fazenda basta 2 de vida
    }
    return false;
};

motivo_bloqueio = function(_acao) {
    switch (_acao) {
        case "botar_ovo": return "Para botar ovo e preciso vida cheia e um espaco livre";
        case "lama":      return "Os escudos ja estao no maximo";
        case "trufa":     return "Para fucar trufa e preciso pelo menos 1 escudo";
        case "chifrada":  return "A vaca esta cansada: atacou no turno passado";
        case "pastar":    return "A vida ja esta cheia";
        case "dar_leite": return (array_length(mao[0]) >= MAO_MAX) ? "Mao cheia (maximo 6 cartas)" : "Para dar leite: vida cheia (na Fazenda, 2 de vida ou mais)";
        case "coaxar":    return "Os 3 espacos de apoio estao ocupados";
        case "dar_luz":   return (slot_livre(0) == -1) ? "Os 3 espacos de apoio estao ocupados" : "Descansando: nasceu um filhote no turno passado";
        case "comer":     return "Nao tem mosca nem libelula para comer";
        case "esconder":  return (terreno_atual != "pantano") ? "So da para se esconder no Pantano" : "Precisa agir exposta antes de se esconder de novo";
    }
    if (e_ataque(_acao)) return "Nao ha alvo: o inimigo esta escondido";
    return "Nao da para usar isso agora";
};

colocar_ativo = function(_l, _carta) {
    var _i = array_get_index(mao[_l], _carta);
    if (_i >= 0) array_delete(mao[_l], _i, 1);
    mao_hover = -1;   // a mão mudou de tamanho: o índice antigo não vale mais
    ativo[_l] = _carta;
    _carta.onde = "ativo";
    _carta.visible = true;
    _carta.hover = false;
    _carta.angulo_alvo = 0;
    _carta.elevacao = 0;
    _carta.destaque = -1;
    _carta.depth = 0;
    _carta.mergulhado = false;
    _carta.saiu_do_brejo = false;
    if (_l == 1) {
        _carta.x = ativo_x;
        _carta.y = -300;
    }
    _carta.anim_squash = 20;
    avisar((_l == 0 ? "Voce colocou " : "Inimigo colocou ") + _carta.nome + " em campo");
    // sanguessuga inimiga cheia esperando um alvo: estoura em quem acabou de entrar
    var _s = ativo[1 - _l];
    if (_s != noone && _s.tipo == "sanguessuga" && _s.hp >= _s.hp_max + _s.SOBREVIDA_MAX) agendar_explosao(1 - _l);
};

// bote na direção do alvo; o dano entra no meio da animação (aplicar_impacto)
atacar = function(_l, _alvo, _dano, _acao) {
    var _atk = ativo[_l];
    var _ax = _atk.x + 32 * _atk.escala;
    var _ay = _atk.y + 44 * _atk.escala;
    var _bx = (_alvo.bbox_left + _alvo.bbox_right) / 2;
    var _by = (_alvo.bbox_top + _alvo.bbox_bottom) / 2;
    _atk.anim_ataque = 24;
    _atk.ataque_dir  = point_direction(_ax, _ay, _bx, _by);
    impacto_timer = 12;
    impacto_alvo  = _alvo;
    impacto_dano  = _dano;
    impacto_veneno = (_acao == "bote");
    impacto_atacante = _atk;
    impacto_suga = (_acao == "mordida");
    _atk.bonus_dano = 0;   // o bônus do leite vale só para este ataque
    avisar(quem(_l) + " usou " + NOMES[$ _acao] + " (" + string(_dano) + " de dano)");
};

botar_ovo = function(_l) {
    var _a = ativo[_l];
    var _s = slot_livre(_l);
    _a.hp -= 1;
    _a.anim_squash = 20;
    _a.anim_wave = 30;
    var _o = instance_create_depth(centro_x + (_s - 1) * apoio_dx, apoio_y[_l], -5, obj_ovo);
    _o.lado = _l;
    _o.slot = _s;
    _o.turno_botado = turno;
    apoio[_l][_s] = _o;
    flutuar(_a.x + 32 * _a.escala, _a.y + 10, "-1", c_red);
    avisar(quem(_l) + " botou um ovo!");
};

// Executa qualquer ação. _alvo só é usado pelos ataques.
executar = function(_l, _acao, _alvo) {
    var _a = ativo[_l];
    var _cx = _a.x + 32 * _a.escala;
    switch (_acao) {
        case "bicada":
        case "investida":
            atacar(_l, _alvo, dano_de(_l, _acao), _acao);
            break;

        case "chifrada":
            _a.ultimo_chifrada = turno;   // fica cansada no próximo turno
            atacar(_l, _alvo, dano_de(_l, _acao), _acao);
            break;

        case "linguada":
        case "bote":
        case "mordida":
            atacar(_l, _alvo, dano_de(_l, _acao), _acao);
            break;

        case "dar_luz":
            criar_filhote(_l);
            _a.anim_squash = 20;
            _a.anim_wave = 24;
            avisar(quem(_l) + " deu a luz a um filhote!");
            break;

        case "esconder":
            _a.mergulhado = true;     // mesma trava do brejo: não pode ser atacada
            _a.anim_squash = 16;
            flutuar(_cx, _a.y + 10, "Sssh...", make_color_rgb(120, 220, 80));
            avisar(quem(_l) + " se escondeu na vegetacao (emboscada!)");
            break;

        case "coaxar":
            var _sl = slot_livre(_l);
            var _bicho = instance_create_depth(centro_x + (_sl - 1) * apoio_dx, apoio_y[_l], -5, obj_inseto);
            _bicho.lado = _l;
            _bicho.slot = _sl;
            _bicho.especie = is_undefined(forcar_sorte) ? choose("mosca", "libelula") : forcar_sorte;   // 50% / 50%
            ultima_sorte = _bicho.especie;
            _bicho.sprite_index = (_bicho.especie == "mosca") ? spr_mosca : spr_libelula;
            apoio[_l][_sl] = _bicho;
            _a.anim_squash = 20;
            _a.anim_wave = 20;
            flutuar(_cx, _a.y + 10, "Croac!", c_lime);
            avisar(quem(_l) + " coaxou e chamou uma " + (_bicho.especie == "mosca" ? "mosca" : "libelula") + "!");
            break;

        case "comer":
            // _alvo é um inseto do próprio apoio
            apoio[_alvo.lado][_alvo.slot] = noone;
            _alvo.morrendo = true;
            _a.anim_ataque = 16;
            _a.ataque_dir = point_direction(_cx, _a.y + 44 * _a.escala, _alvo.x, _alvo.y);
            if (_alvo.especie == "mosca") {
                var _hp0 = _a.hp;
                _a.hp = min(_a.hp_max, _a.hp + 1);
                flutuar(_cx, _a.y + 10, "Nham! +" + string(_a.hp - _hp0) + " HP", c_lime);
                avisar(quem(_l) + " comeu uma mosca (+" + string(_a.hp - _hp0) + " HP)");
            } else {
                _a.bonus_dano += 1;
                flutuar(_cx, _a.y + 10, "Nham! +1 de dano", c_orange);
                avisar(quem(_l) + " comeu uma libelula (+1 de dano no proximo ataque)");
            }
            break;

        case "botar_ovo":
            botar_ovo(_l);
            break;

        case "pastar":
            var _cura = 1;
            var _hp_antes = _a.hp;
            _a.hp = min(_a.hp_max, _a.hp + _cura);
            _a.anim_wave = 24;
            _a.anim_squash = 16;
            _a.anim_cor = make_color_rgb(110, 180, 70);
            _a.anim_cor_t = 20;
            flutuar(_cx, _a.y + 10, "+" + string(_a.hp - _hp_antes), c_lime);
            avisar(quem(_l) + " pastou (+" + string(_a.hp - _hp_antes) + " HP)");
            break;

        case "dar_leite":
            var _leite = instance_create_depth(_cx - 32 * _a.escala, _a.y, -10, obj_leite);
            _leite.lado = _l;
            if (_l == 1) {
                _leite.visible = false;
                _leite.y = -300;
            }
            array_push(mao[_l], _leite);
            _a.anim_squash = 20;
            _a.anim_cor = c_white;
            _a.anim_cor_t = 24;
            flutuar(_cx, _a.y + 10, "+1 Balde de Leite", c_white);
            avisar(quem(_l) + " deu leite! (+1 item na mao)");
            break;

        case "lama":
            var _ganho = (_a.habitat == terreno_atual) ? 2 : 1;   // na Fazenda rende +2
            var _antes = _a.escudo;
            _a.escudo = min(_a.escudo_max, _a.escudo + _ganho);
            _a.anim_wave = 30;
            _a.anim_squash = 20;
            _a.anim_cor = make_color_rgb(122, 84, 52);
            _a.anim_cor_t = 24;
            flutuar(_cx, _a.y + 10, "+" + string(_a.escudo - _antes) + " escudo", make_color_rgb(200, 150, 100));
            avisar(quem(_l) + " rolou na lama (+" + string(_a.escudo - _antes) + " escudo)");
            break;

        case "trufa":
            var _chance = chance_trufa(_a.escudo);
            var _achou = is_undefined(forcar_sorte) ? (random(100) < _chance) : forcar_sorte;
            ultima_sorte = _achou;
            if (_achou) {
                _a.escudo = 0;
                _a.anim_cor = make_color_rgb(255, 210, 60);
                _a.anim_cor_t = 30;
                flutuar(_cx, _a.y - 10, "TRUFA DOURADA!", c_yellow);
                atacar(_l, _alvo, dano_de(_l, "trufa"), "trufa");
            } else {
                _a.escudo -= 1;
                _a.anim_shake = 12;
                flutuar(_cx, _a.y + 10, "Nada... (-1 escudo)", make_color_rgb(200, 190, 180));
                avisar(quem(_l) + " fucou e nao achou a trufa (" + string(_chance) + "%)");
            }
            break;
    }
};

// O animal ativo morreu: pintinhos fogem, ovos racham (sem sujar)
matar_ativo = function(_l) {
    var _a = ativo[_l];
    avisar(quem(_l) + " caiu!");
    _a.morrendo = true;
    ativo[_l] = noone;
    for (var _i = 0; _i < 3; _i++) {
        var _o = apoio[_l][_i];
        if (_o == noone) continue;
        if (_o.object_index == obj_pintinho || _o.object_index == obj_inseto || _o.object_index == obj_filhote) _o.fugindo = true;
        else if (_o.object_index == obj_ovo) _o.quebrando = true;
        apoio[_l][_i] = noone;
    }
    perdas[_l] += 1;
    if (perdas[_l] == 1 && !terreno_usado[_l]) {
        avisar((_l == 0 ? "Sua" : "A") + " carta de terreno " + (_l == 0 ? "foi liberada!" : "do inimigo foi liberada!"));
    }
    if (!restam_animais(_l)) vencedor = 1 - _l;   // sem animal na mão nem no baralho
};

// ---------------- ITENS ----------------
cura_leite = function() {
    return 1;
};

// usa um item da mão no animal em campo (não gasta a ação, 1 por turno)
usar_item = function(_l, _item) {
    var _a = ativo[_l];
    if (_a == noone) return;
    var _i = array_get_index(mao[_l], _item);
    if (_i >= 0) array_delete(mao[_l], _i, 1);
    mao_hover = -1;
    item_usado = true;
    if (_item.tipo == "leite") {
        var _hp_antes = _a.hp;
        _a.hp = max(_a.hp, min(_a.hp_max, _a.hp + cura_leite()));   // não apaga a sobrevida da sanguessuga
        _a.anim_wave = 24;
        _a.anim_cor = c_white;
        _a.anim_cor_t = 24;
        flutuar(_a.x + 32 * _a.escala, _a.y + 10, "+" + string(_a.hp - _hp_antes), c_lime);
        var _txt_buff = "";
        if (terreno_atual == "fazenda") {   // na Fazenda: +1 de dano no próximo ataque
            _a.bonus_dano += 1;
            flutuar(_a.x + 32 * _a.escala, _a.y + 50, "+1 de dano", c_orange);
            _txt_buff = " e +1 de dano";
        }
        avisar((_l == 0 ? "Voce usou" : "Inimigo usou") + " Balde de Leite (+" + string(_a.hp - _hp_antes) + " HP" + _txt_buff + ")");
    }
    // a carta voa até o animal e some
    if (_l == 1) {
        _item.visible = true;
        _item.x = 24;
        _item.y = 34;
        _item.escala = 1;
    }
    _item.onde = "usado";
    _item.angulo_alvo = 0;
    _item.escala_alvo = 1.2;
    _item.alvo_x = _a.x + 20;
    _item.alvo_y = _a.y + 20;
    _item.morrendo = true;
};

aplicar_impacto = function() {
    var _alvo = impacto_alvo;
    var _tirou = aplicar_dano(_alvo, impacto_dano);
    // Mordida: a sanguessuga recupera o HP que tirou (escudo, mosca, ovo e filhote não têm sangue)
    if (impacto_suga && _tirou > 0 && instance_exists(impacto_atacante) && !impacto_atacante.morrendo
        && ativo[impacto_atacante.lado] == impacto_atacante) {
        sugar(impacto_atacante, _tirou);
    }
    impacto_suga = false;
    // Bote: envenena o animal (ovos e insetos morrem com a mordida)
    if (impacto_veneno && instance_exists(_alvo) && _alvo.object_index != obj_ovo
        && _alvo.object_index != obj_inseto && !_alvo.morrendo) {
        _alvo.veneno = 2;   // renova; não acumula
        flutuar(_alvo.x + 32 * _alvo.escala, _alvo.y + 60, "Envenenado!", make_color_rgb(120, 220, 80));
    }
    impacto_veneno = false;
};

// veneno: no início da vez do envenenado, tira 1 (mosca segura; escudo segura). Devolve true se agiu.
aplicar_veneno = function(_l) {
    var _a = ativo[_l];
    if (_a == noone || _a.veneno <= 0) return false;
    _a.veneno -= 1;
    var _cx = _a.x + 32 * _a.escala;
    var _moscas = insetos_de(_l, "mosca");
    if (array_length(_moscas) > 0) {
        var _m = _moscas[0];
        apoio[_m.lado][_m.slot] = noone;
        _m.morrendo = true;
        flutuar(_m.x, _m.y - 30, "Mosca segurou o veneno", make_color_rgb(120, 220, 80));
    } else if (_a.escudo > 0) {
        _a.escudo -= 1;
        flutuar(_cx, _a.y + 10, "Veneno: -1 escudo", make_color_rgb(120, 220, 80));
    } else {
        _a.hp -= 1;
        _a.anim_flash = 8;
        _a.anim_shake = 12;
        _a.anim_cor = make_color_rgb(90, 200, 60);
        _a.anim_cor_t = 20;
        flutuar(_cx, _a.y + 10, "Veneno: -1", make_color_rgb(120, 220, 80));
    }
    avisar(quem(_l) + " sofreu com o veneno");
    if (_a.hp <= 0) {
        _a.hp = 0;
        matar_ativo(_l);
    }
    return true;
};

// aplica dano em qualquer alvo: ovo, inseto, filhote ou animal em campo.
// Devolve quanto HP saiu de um animal (é o que a sanguessuga suga).
aplicar_dano = function(_alvo, _dano_in) {
    if (!instance_exists(_alvo)) return 0;
    if (_alvo.object_index == obj_inseto) {
        apoio[_alvo.lado][_alvo.slot] = noone;
        _alvo.morrendo = true;
        flutuar(_alvo.x, _alvo.y - 30, "Splat!", c_white);
        avisar("Uma " + (_alvo.especie == "mosca" ? "mosca" : "libelula") + " foi derrubada");
        return 0;
    }
    if (_alvo.object_index == obj_filhote) {
        apoio[_alvo.lado][_alvo.slot] = noone;
        _alvo.morrendo = true;
        flutuar(_alvo.x, _alvo.y - 30, "Ploc!", make_color_rgb(255, 120, 120));
        avisar("Um filhote de sanguessuga foi esmagado");
        return 0;
    }
    var _tirou = 0;
    if (_alvo.object_index == obj_ovo) {
        apoio[_alvo.lado][_alvo.slot] = noone;
        gema[_alvo.lado][_alvo.slot] = 2;   // suja agora e durante o próximo turno
        _alvo.quebrando = true;
        flutuar(_alvo.x, _alvo.y - 30, "Splash!", c_yellow);
        avisar("Um ovo foi quebrado! O espaco ficou sujo de gema");
    } else {
        var _dano = _dano_in;
        var _cx = _alvo.x + 32 * _alvo.escala;
        // uma mosca entra na frente e segura 1 de dano
        var _moscas = insetos_de(_alvo.lado, "mosca");
        if (_dano > 0 && array_length(_moscas) > 0) {
            var _m = _moscas[0];
            apoio[_m.lado][_m.slot] = noone;
            _m.morrendo = true;
            _dano -= 1;
            flutuar(_m.x, _m.y - 30, "Mosca protegeu!", c_white);
        }
        // escudos absorvem primeiro (1 de dano cada)
        var _abs = min(_alvo.escudo, _dano);
        if (_abs > 0) {
            _alvo.escudo -= _abs;
            _dano -= _abs;
            flutuar(_cx + 40, _alvo.y + 40, "-" + string(_abs) + " escudo", make_color_rgb(200, 150, 100));
        }
        _alvo.anim_shake = 18;
        _alvo.anim_wave  = 36;
        if (_dano > 0) {
            _tirou = min(_dano, max(0, _alvo.hp));
            _alvo.hp -= _dano;
            _alvo.anim_flash = 8;
            flutuar(_cx, _alvo.y + 10, "-" + string(_dano), c_red);
        }
        if (_alvo.hp <= 0) {
            _alvo.hp = 0;
            matar_ativo(_alvo.lado);
        }
    }
    return _tirou;
};

// ---------------- SANGUESSUGA ----------------
// depois que nasce um filhote, o turno seguinte é de descanso (nenhum filhote nasce)
filhote_liberado = function(_l) {
    return (turno - ultimo_filhote[_l] >= 2);
};

criar_filhote = function(_l) {
    if (!filhote_liberado(_l)) return false;
    var _s = slot_livre(_l);
    if (_s == -1) return false;
    ultimo_filhote[_l] = turno;
    var _f = instance_create_depth(centro_x + (_s - 1) * apoio_dx, apoio_y[_l], -5, obj_filhote);
    _f.lado = _l;
    _f.slot = _s;
    _f.turno_nasceu = turno;
    apoio[_l][_s] = _f;
    flutuar(_f.x, _f.y - 30, "Filhote!", make_color_rgb(255, 140, 120));
    return true;
};

// a Mordida devolve vida; acima do máximo vira sobrevida (com 2, ela estoura)
sugar = function(_a, _n) {
    var _l = _a.lado;
    var _sob_antes = max(0, _a.hp - _a.hp_max);
    _a.hp = min(_a.hp_max + _a.SOBREVIDA_MAX, _a.hp + _n);
    var _sob = max(0, _a.hp - _a.hp_max);
    _a.anim_squash = 18;
    _a.anim_cor = make_color_rgb(200, 40, 60);
    _a.anim_cor_t = 24;
    flutuar(_a.x + 32 * _a.escala, _a.y + 40, "Sugou +" + string(_n), make_color_rgb(255, 110, 120));
    if (_sob >= _a.SOBREVIDA_MAX) {
        agendar_explosao(_l);
        return;
    }
    if (_sob > _sob_antes) {
        avisar(quem(_l) + " inchou: " + string(_sob) + " de sobrevida");
        // no Pântano, cada sobrevida ganha traz um filhote
        if (_a.habitat == terreno_atual) {
            var _nasceu = 0;
            if (criar_filhote(_l)) _nasceu++;   // no máximo 1 por vez (e com pausa de 1 turno)
            if (_nasceu > 0) avisar("O pantano trouxe um filhote de sanguessuga");
            else if (!filhote_liberado(_l)) avisar("Nenhum filhote: ela esta descansando do ultimo");
        }
    }
};

agendar_explosao = function(_l) {
    var _a = ativo[_l];
    if (ativo[1 - _l] == noone) {   // sem alvo: espera o próximo animal entrar
        avisar(quem(_l) + " esta cheia: estoura no proximo animal que entrar!");
        return;
    }
    if (explosao_timer > 0) return;
    explosao_timer = 36;
    explosao_lado  = _l;
    _a.anim_shake  = 36;
    _a.anim_cor    = make_color_rgb(220, 30, 50);
    _a.anim_cor_t  = 36;
    flutuar(_a.x + 32 * _a.escala, _a.y - 10, "Vai estourar!", make_color_rgb(255, 80, 90));
    espera = max(espera, 40);
};

// ela morre e o animal inimigo leva 6 de dano (escondido: só 1/4, arredondado para baixo)
explodir = function() {
    var _l = explosao_lado;
    var _a = ativo[_l];
    if (_a == noone || _a.tipo != "sanguessuga") return;
    explosao_fx = 40;
    explosao_x  = _a.x + 32 * _a.escala;
    explosao_y  = _a.y + 44 * _a.escala;
    tremor = 26;
    flutuar(explosao_x, _a.y - 10, "SPLOSH!", make_color_rgb(255, 60, 70));
    avisar(quem(_l) + " EXPLODIU!");
    var _alvo = ativo[1 - _l];
    _a.hp = 0;
    matar_ativo(_l);   // ela morre primeiro: se os dois lados ficarem sem animais, o sacrifício vence
    if (_alvo != noone && !_alvo.morrendo) {
        var _dano = _alvo.mergulhado ? (6 div 4) : 6;
        if (_alvo.mergulhado) avisar("O alvo estava escondido: so " + string(_dano) + " de dano");
        _alvo.anim_cor = make_color_rgb(200, 30, 40);
        _alvo.anim_cor_t = 30;
        aplicar_dano(_alvo, _dano);
    }
    espera = max(espera, 50);
};

// início da vez do dono: filhotes que passaram pela vez do inimigo sem serem atacados
// sugam 1 de SOBREVIDA da mãe (nunca a vida normal) e se jogam no inimigo (1 de dano).
// Devolve frames de espera.
alimentar_filhotes = function(_l) {
    var _mae = ativo[_l];
    if (_mae == noone || _mae.tipo != "sanguessuga") return 0;
    var _alvo = ativo[1 - _l];
    if (_alvo == noone || _alvo.mergulhado) return 0;   // inimigo escondido: os filhotes esperam
    var _resta = _alvo.hp + _alvo.escudo + array_length(insetos_de(1 - _l, "mosca"));   // não desperdiça filhote
    var _n = 0;
    for (var _i = 0; _i < 3; _i++) {
        var _f = apoio[_l][_i];
        if (_f == noone || _f.object_index != obj_filhote || _f.turno_nasceu >= turno) continue;
        if (_mae.hp <= _mae.hp_max || _resta <= 0) break;
        _mae.hp -= 1;
        _resta -= 1;
        apoio[_l][_i] = noone;
        _f.alvo = _alvo;
        _f.alvo_x = _alvo.x + 32 * _alvo.escala;
        _f.alvo_y = _alvo.y + 44 * _alvo.escala;
        _f.espera_explodir = _n * 16;
        _f.depth = -8;
        _n++;
    }
    if (_n == 0) return 0;
    _mae.anim_wave = 24;
    flutuar(_mae.x + 32 * _mae.escala, _mae.y + 10, "-" + string(_n) + " sobrevida", make_color_rgb(255, 110, 120));
    avisar((_n == 1) ? "Um filhote sugou a sobrevida e se jogou no inimigo!" : string(_n) + " filhotes sugaram a sobrevida e se jogaram no inimigo!");
    return 45 + _n * 16;
};

// algum filhote está no meio da explosão? (o turno espera)
filhote_ocupado = function() {
    var _ocupado = false;
    with (obj_filhote) if (alvo != noone) _ocupado = true;
    return _ocupado;
};

// chamado pelo filhote quando ele chega no alvo
impacto_filhote = function(_f) {
    var _alvo = _f.alvo;
    flutuar(_f.alvo_x, _f.alvo_y - 20, "Ploc!", make_color_rgb(255, 90, 90));
    if (instance_exists(_alvo) && !_alvo.morrendo && ativo[_alvo.lado] == _alvo) aplicar_dano(_alvo, 1);
};

// Ovos botados em um turno anterior chocam quando o dono vai agir de novo
chocar_ovos = function(_l) {
    var _n = 0;
    for (var _i = 0; _i < 3; _i++) {
        var _o = apoio[_l][_i];
        if (_o != noone && _o.object_index == obj_ovo && _o.turno_botado < turno) {
            var _p = instance_create_depth(_o.x, _o.y, -5, obj_pintinho);
            _p.lado = _l;
            _p.slot = _i;
            apoio[_l][_i] = _p;
            instance_destroy(_o);
            flutuar(_p.x, _p.y - 30, "Piu!", c_yellow);
            avisar("Um ovo chocou! Nasceu um pintinho (+1 na Bicada)");
            _n++;
        }
    }
    return _n;
};

// ---------------- BREJO E ENXAME (sapo) ----------------
// início da vez do dono: o sapo que estava no brejo sai (e fica exposto)
sair_do_brejo = function(_l) {
    var _a = ativo[_l];
    if (_a == noone) return;
    _a.saiu_do_brejo = false;
    if (_a.mergulhado) {
        _a.mergulhado = false;
        _a.saiu_do_brejo = true;
        _a.anim_squash = 16;
        avisar(quem(_l) + ((_a.tipo == "cobra") ? " saiu do esconderijo!" : " saiu do brejo!"));
    }
};

calcular_enxame = function(_l) {
    var _lib = array_length(insetos_de(_l, "libelula"));
    var _mos = array_length(insetos_de(_l, "mosca"));
    var _d = 0;
    if (_lib >= 3) _d += 2;
    else if (_lib == 2) _d += 1;
    if (_mos >= 3) _d += 1;
    return _d;
};

// depois de qualquer ação: o sapo mergulha ou solta o enxame. Devolve frames extras de espera.
pos_acao = function(_l) {
    var _a = ativo[_l];
    if (_a == noone || _a.tipo != "sapo") return 0;
    var _em_casa = (_a.habitat == terreno_atual);
    var _ataca = (!_em_casa) || _a.saiu_do_brejo;   // no Pântano, só quando saiu do brejo
    if (_em_casa && !_a.saiu_do_brejo) {
        _a.mergulhado = true;
        avisar(quem(_l) + " mergulhou no brejo");
    }
    var _d = calcular_enxame(_l);
    if (_ataca && _d > 0) {
        enxame_timer = 34;
        enxame_lado  = _l;
        enxame_dano  = _d;
        return 40;
    }
    return 0;
};

disparar_enxame = function() {
    var _l = enxame_lado;
    var _alvo = noone;
    if (ativo_alvejavel(1 - _l)) _alvo = ativo[1 - _l];
    else {
        var _ex = alvos_extra_de(1 - _l);
        if (array_length(_ex) > 0) _alvo = _ex[0];   // sem sorteio: os dois computadores precisam escolher o mesmo alvo
    }
    if (_alvo == noone) return;
    var _bx = (_alvo.bbox_left + _alvo.bbox_right) / 2;
    var _by = (_alvo.bbox_top + _alvo.bbox_bottom) / 2;
    var _ins = insetos_de(_l, "");
    for (var _i = 0; _i < array_length(_ins); _i++) {
        _ins[_i].anim_ataque = 20;
        _ins[_i].ataque_dir = point_direction(_ins[_i].x, _ins[_i].y, _bx, _by);
    }
    avisar("O enxame atacou! (" + string(enxame_dano) + " de dano)");
    aplicar_dano(_alvo, enxame_dano);
};

// ---------------- TROCA DE TERRENO ----------------
motivo_terreno = function(_l, _carta) {
    if (terreno_usado[_l]) return "Voce ja trocou o terreno nesta partida";
    if (perdas[_l] < 1) return "Libera quando voce perder o 1o animal";
    if (enraizado > 0) return "O terreno esta enraizado por mais " + string(enraizado) + " turno(s)";
    if (_carta.terreno == terreno_atual) return "Esse terreno ja esta em campo";
    if (item_usado) return "Voce ja usou 1 item neste turno";
    return "";
};

pode_trocar_terreno = function(_l, _carta) {
    return (motivo_terreno(_l, _carta) == "");
};

trocar_terreno = function(_l, _carta) {
    var _i = array_get_index(mao[_l], _carta);
    if (_i >= 0) array_delete(mao[_l], _i, 1);
    mao_hover = -1;
    item_usado = true;
    terreno_usado[_l] = true;
    terreno_anterior = terreno_atual;
    terreno_atual = _carta.terreno;
    enraizado = 3;
    terreno_anim = 40;
    // fora de casa o sapo não fica no brejo
    for (var _k = 0; _k < 2; _k++) {
        if (ativo[_k] != noone && ativo[_k].mergulhado && ativo[_k].habitat != terreno_atual) ativo[_k].mergulhado = false;
    }
    if (_l == 1) {
        _carta.visible = true;
        _carta.x = 24;
        _carta.y = 34;
        _carta.escala = 1;
    }
    _carta.onde = "usado";
    _carta.angulo_alvo = 0;
    _carta.escala_alvo = 2;
    _carta.alvo_x = terreno_x;
    _carta.alvo_y = terreno_y;
    _carta.morrendo = true;
    // 1 troca por partida: a outra carta de terreno sai do jogo (da mão e do baralho)
    for (var _i = array_length(mao[_l]) - 1; _i >= 0; _i--) {
        var _o = mao[_l][_i];
        if (_o.tipo == "terreno") {
            array_delete(mao[_l], _i, 1);
            _o.onde = "usado";
            _o.alvo_y = (_l == 0) ? room_height + 300 : -300;
            _o.morrendo = true;
        }
    }
    for (var _i = array_length(baralho[_l]) - 1; _i >= 0; _i--) {
        if (baralho[_l][_i].obj == obj_carta_terreno) array_delete(baralho[_l], _i, 1);
    }
    avisar((_l == 0 ? "Voce colocou" : "Inimigo colocou") + " o terreno " + (terreno_atual == "pantano" ? "Pantano" : "Fazenda") + " em campo! (enraizado por 3 turnos)");
};

// IA: escolhe a ação do inimigo de acordo com o animal
escolher_acao_ia = function() {
    var _a = ativo[1];
    if (_a == noone) return "";
    if (DIFICULDADE == 0) {            // FÁCIL: qualquer ação que dê para usar
        var _v = acoes_validas(1);
        return (array_length(_v) > 0) ? _v[irandom(array_length(_v) - 1)] : "";
    }
    if (DIFICULDADE == 2) return acao_dificil();
    // NORMAL: regras simples por animal
    if (_a.tipo == "cobra") {
        // no Pântano: esconde quando o alvo já está envenenado, e sai com emboscada
        var _alvo_env = (ativo[0] != noone && ativo[0].veneno > 0);
        if (pode_usar(1, "esconder") && _alvo_env) return "esconder";
        if (pode_usar(1, "bote")) return "bote";
        if (pode_usar(1, "esconder")) return "esconder";
        return "";
    }
    if (_a.tipo == "sanguessuga") {
        var _fil = array_length(filhotes_de(1));
        // com sobrevida e nenhum filhote esperando: um filhote para sugar na próxima vez
        if (_a.hp > _a.hp_max && _fil == 0 && pode_usar(1, "dar_luz")) return "dar_luz";
        if (pode_usar(1, "mordida")) return "mordida";
        if (pode_usar(1, "dar_luz")) return "dar_luz";
        return "";
    }
    if (_a.tipo == "sapo") {
        // comer é de graça (feito antes, em "inimigo_item"); aqui só Linguada ou Coaxar
        if (pode_usar(1, "coaxar") && random(1) < 0.6) return "coaxar";
        if (pode_usar(1, "linguada")) return "linguada";
        if (pode_usar(1, "coaxar")) return "coaxar";
        return "";
    }
    if (_a.tipo == "vaca") {
        var _leites = 0;
        for (var _i = 0; _i < array_length(mao[1]); _i++) if (mao[1][_i].tipo == "leite") _leites++;
        if (pode_usar(1, "chifrada")) return "chifrada";
        if (pode_usar(1, "dar_leite") && _leites < 2) return "dar_leite";   // prepara o próximo golpe
        if (pode_usar(1, "pastar")) return "pastar";
        if (pode_usar(1, "dar_leite")) return "dar_leite";
        return "";
    }
    if (_a.tipo == "galinha") {
        if (pode_usar(1, "botar_ovo") && random(1) < 0.6) return "botar_ovo";
        return "bicada";
    }
    if (_a.tipo == "porco") {
        var _ch = chance_trufa(_a.escudo);
        var _vida = (ativo[0] != noone) ? ativo[0].hp + ativo[0].escudo : 99;
        if (_ch >= 100 && pode_usar(1, "trufa")) return "trufa";            // garantida
        if (_vida <= _a.dano_base) return "investida";                       // termina o serviço
        if (_ch >= 50 && pode_usar(1, "trufa") && random(1) < 0.5) return "trufa";   // arrisca
        if (pode_usar(1, "lama") && random(1) < 0.7) return "lama";
        return "investida";
    }
    return "";
};

// ---------------- IA: NÍVEIS DE DIFICULDADE ----------------
acoes_validas = function(_l) {
    var _r = [];
    for (var _i = 0; _i < array_length(ativo[_l].acoes); _i++) {
        if (pode_usar(_l, ativo[_l].acoes[_i])) array_push(_r, ativo[_l].acoes[_i]);
    }
    return _r;
};

// quanto dano o animal do jogador aguenta (vida + escudos + moscas na frente)
vida_efetiva = function(_l) {
    var _a = ativo[_l];
    if (_a == noone) return 99;
    return _a.hp + _a.escudo + array_length(insetos_de(_l, "mosca"));
};

// nota de um animal da mão da CPU contra o animal do jogador (difícil)
nota_animal = function(_c) {
    var _n = random(0.5);                             // desempate
    if (_c.habitat == terreno_atual) _n += 3;         // em casa
    if (ativo[0] != noone) {
        var _linha = MATCHUP[$ ativo[0].tipo];
        if (!is_undefined(_linha) && !is_undefined(_linha[$ _c.tipo])) _n += _linha[$ _c.tipo];
    }
    return _n;
};

escolher_animal_ia = function() {
    var _an = animais_na_mao(1);
    if (DIFICULDADE < 2) return _an[irandom(array_length(_an) - 1)];
    var _melhor = _an[0];
    var _max = -999;
    for (var _i = 0; _i < array_length(_an); _i++) {
        var _n = nota_animal(_an[_i]);
        if (_n > _max) { _max = _n; _melhor = _an[_i]; }
    }
    return _melhor;
};

// em quem bater
escolher_alvo_ia = function(_acao) {
    var _vis = ativo_alvejavel(0) ? ativo[0] : noone;
    var _ex = alvos_extra_de(0);
    if (array_length(_ex) == 0) return _vis;
    if (_vis == noone) return _ex[irandom(array_length(_ex) - 1)];
    if (DIFICULDADE == 0) return (random(1) < 0.5) ? _ex[irandom(array_length(_ex) - 1)] : _vis;
    if (DIFICULDADE == 1) return (_acao != "trufa" && random(1) < 0.4) ? _ex[irandom(array_length(_ex) - 1)] : _vis;
    // DIFÍCIL
    if (dano_de(1, _acao) >= vida_efetiva(0)) return _vis;              // dá para matar: mata
    if (_acao == "bote" && _vis.veneno == 0) return _vis;                // envenena o animal
    if (_acao == "mordida" || _acao == "trufa") return _vis;             // sugar vida / golpe grande
    if (_vis.tipo == "sanguessuga" && _vis.hp > _vis.hp_max) return _vis;   // tira a sobrevida (segura explosão e filhotes)
    var _ovos = ovos_de(0);
    if (array_length(_ovos) > 0) return _ovos[0];                        // ovo vira pintinho na próxima vez: quebra
    var _lib = insetos_de(0, "libelula");
    if (array_length(_lib) >= 2) return _lib[0];                         // desmancha o enxame
    return _vis;
};

// DIFÍCIL: ação pensada para cada animal
acao_dificil = function() {
    var _a = ativo[1];
    var _vis = ativo_alvejavel(0);
    var _vida = vida_efetiva(0);
    switch (_a.tipo) {
        case "galinha":
            if (_vis && pode_usar(1, "bicada") && dano_de(1, "bicada") >= _vida) return "bicada";
            if (pode_usar(1, "botar_ovo") && (terreno_atual == "fazenda" || contar_pintinhos(1) == 0)) return "botar_ovo";
            if (pode_usar(1, "bicada")) return "bicada";
            if (pode_usar(1, "botar_ovo")) return "botar_ovo";
            return "";
        case "porco":
            if (_a.escudo >= 3 && pode_usar(1, "trufa")) return "trufa";          // trufa garantida
            if (_vis && pode_usar(1, "investida") && dano_de(1, "investida") >= _vida) return "investida";
            if (pode_usar(1, "lama")) return "lama";
            if (pode_usar(1, "investida")) return "investida";
            return "";
        case "vaca":
            if (pode_usar(1, "chifrada")) return "chifrada";
            if (pode_usar(1, "dar_leite")) return "dar_leite";                   // leite = +1 de dano depois
            if (pode_usar(1, "pastar")) return "pastar";
            return "";
        case "sapo":
            if (_vis && pode_usar(1, "linguada") && dano_de(1, "linguada") >= _vida) return "linguada";
            if (pode_usar(1, "coaxar")) return "coaxar";                         // monta o exército
            if (pode_usar(1, "linguada")) return "linguada";
            return "";
        case "cobra":
            if (ativo[0] != noone && ativo[0].veneno > 0 && pode_usar(1, "esconder")) return "esconder";
            if (pode_usar(1, "bote")) return "bote";
            if (pode_usar(1, "esconder")) return "esconder";
            return "";
        case "sanguessuga":
            if (_vis && pode_usar(1, "mordida")) return "mordida";               // suga do animal
            if (pode_usar(1, "dar_luz")) return "dar_luz";
            if (pode_usar(1, "mordida")) return "mordida";
            return "";
    }
    return "";
};

// a CPU joga esta carta de terreno agora?
ia_quer_terreno = function(_carta) {
    if (!pode_trocar_terreno(1, _carta)) return false;
    var _ai = ativo[1];
    if (_ai == noone || DIFICULDADE == 0) return false;      // fácil não troca terreno
    if (_carta.terreno == _ai.habitat) return true;          // leva a luta para a casa dela
    if (DIFICULDADE == 2 && _ai.habitat != terreno_atual && ativo[0] != noone && ativo[0].habitat == terreno_atual) {
        return true;                                         // difícil: tira o jogador de casa
    }
    return false;
};

// ---------------- MULTIPLAYER ----------------
proxima_fase = function(_l) {      // depois que o lado _l age
    if (_l == primeiro) return (_l == 0) ? "inicio_inimigo" : "inicio_jogador";
    return "inicio_turno";
};

enviar = function(_msg) {
    if (online && instance_exists(obj_rede)) obj_rede.enviar_msg(_msg);
};

// resumo do estado visto pelo lado _eu (os dois computadores devem bater)
estado_chk = function(_eu) {
    var _s = string(turno) + terreno_atual;
    for (var _k = 0; _k < 2; _k++) {
        var _l = (_k == 0) ? _eu : 1 - _eu;
        var _a = ativo[_l];
        _s += "|" + ((_a == noone) ? "-" : _a.tipo + string(_a.hp) + "e" + string(_a.escudo) + "v" + string(_a.veneno));
        _s += "m" + string(array_length(mao[_l])) + "b" + string(array_length(baralho[_l]));
        for (var _i = 0; _i < 3; _i++) _s += (apoio[_l][_i] == noone) ? "." : object_get_name(apoio[_l][_i].object_index);
    }
    return _s;
};

// ação do jogador local: executa e manda para o amigo (com o resultado da sorte)
jogar_acao = function(_acao, _alvo) {
    var _chk = estado_chk(0);
    ultima_sorte = undefined;
    executar(0, _acao, _alvo);
    var _m = { t: "acao", a: _acao, chk: _chk };
    if (_alvo != noone) _m.alvo = (_alvo == ativo[1]) ? -1 : _alvo.slot;
    if (!is_undefined(ultima_sorte)) _m.sorte = ultima_sorte;
    enviar(_m);
};

// repete a jogada que o amigo fez na máquina dele (ele é o lado 1 aqui)
processar_remoto = function(_m) {
    switch (_m.t) {
        case "colocar":
            colocar_ativo(1, mao[1][_m.i]);
            espera = 40;
            break;
        case "item":
            var _it = mao[1][_m.i];
            if (_it.tipo == "terreno") trocar_terreno(1, _it);
            else usar_item(1, _it);
            espera = 40;
            break;
        case "comer":
            executar(1, "comer", apoio[1][_m.s]);
            espera = 20;
            break;
        case "acao":
            if (_m.chk != estado_chk(1)) avisar("AVISO: os jogos dessincronizaram!");
            var _alvo = noone;
            if (variable_struct_exists(_m, "alvo")) _alvo = (_m.alvo == -1) ? ativo[0] : apoio[0][_m.alvo];
            forcar_sorte = _m[$ "sorte"];
            executar(1, _m.a, _alvo);
            forcar_sorte = undefined;
            espera = 50 + pos_acao(1);
            fase = proxima_fase(1);
            break;
        case "passar":
            avisar("Seu amigo encerrou o turno");
            espera = 20;
            fase = proxima_fase(1);
            break;
    }
};

// baralho <-> texto (para mandar pela rede)
codificar_baralho = function(_b) {
    var _r = [];
    for (var _i = 0; _i < array_length(_b); _i++) array_push(_r, object_get_name(_b[_i].obj) + ":" + _b[_i].terreno);
    return _r;
};
decodificar_baralho = function(_r) {
    var _b = [];
    for (var _i = 0; _i < array_length(_r); _i++) {
        var _p = string_split(_r[_i], ":");
        array_push(_b, { obj: asset_get_index(_p[0]), terreno: (array_length(_p) > 1) ? _p[1] : "" });
    }
    return _b;
};

// o anfitrião embaralha os dois baralhos e manda; o convidado usa os que chegaram (espelhados)
if (modo == "host") {
    enviar({ t: "inicio", b0: codificar_baralho(baralho[0]), b1: codificar_baralho(baralho[1]) });
} else if (modo == "cliente") {
    var _rec = global.baralhos_recebidos;
    baralho[0] = decodificar_baralho(_rec.b1);
    baralho[1] = decodificar_baralho(_rec.b0);
}

// ---------------- MÃO INICIAL ----------------
// 3 cartas para cada lado. Como o baralho só tem 2 cartas que não são animais,
// sempre vem pelo menos 1 animal.
for (var _l = 0; _l < 2; _l++) repeat (MAO_INICIAL) comprar(_l, false);
historico = [];
mensagem = "";
