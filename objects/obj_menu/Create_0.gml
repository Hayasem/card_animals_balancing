/// obj_menu - Create
// Menu inicial: Jogar / Sair -> Hospedar sala, Entrar na sala, Contra a CPU -> dificuldade.
display_set_gui_size(room_width, room_height);
K  = room_height / 768;   // o menu foi montado para 768 de altura: tudo cresce na mesma proporção
OY = 0;
// primeira vez que o jogo abre: tela cheia (F11 volta para janela)
if (!variable_global_exists("tela_iniciada")) {
    global.tela_iniciada = true;
    window_set_fullscreen(true);
}
tela = "principal";   // "principal", "jogar", "cpu", "hospedar", "entrar"
ip_texto = "";
botoes = [];          // botões da tela atual: { x, y, w, h, txt, id }
botao_hover = "";
t = 0;
if (!instance_exists(obj_rede)) instance_create_depth(0, 0, 0, obj_rede);

// monta os botões da tela (centralizados, um embaixo do outro)
montar = function() {
    var _lista = [];
    switch (tela) {
        case "principal": _lista = [["jogar", "Jogar"], ["tela", "Tela cheia (F11)"], ["sair", "Sair"]]; break;
        case "jogar":     _lista = [["hospedar", "Hospedar sala"], ["entrar", "Entrar na sala"], ["cpu", "Contra a CPU"], ["voltar", "Voltar"]]; break;
        case "cpu":       _lista = [["facil", "Facil"], ["normal", "Normal"], ["dificil", "Dificil"], ["voltar", "Voltar"]]; break;
        case "hospedar":  _lista = [["cancelar", "Cancelar"]]; break;
        case "entrar":    _lista = [["conectar", "Conectar"], ["cancelar", "Voltar"]]; break;
    }
    botoes = [];
    var _y0 = ((tela == "entrar") ? 430 : ((tela == "hospedar") ? 560 : 300)) * K;
    for (var _i = 0; _i < array_length(_lista); _i++) {
        array_push(botoes, { x: room_width / 2 - 150 * K, y: _y0 + _i * 70 * K, w: 300 * K, h: 54 * K, id: _lista[_i][0], txt: _lista[_i][1] });
    }
};

ir_para = function(_tela) {
    tela = _tela;
    if (tela == "entrar") keyboard_string = ip_texto;
    montar();
};

// começa a partida contra a CPU
jogar_cpu = function(_dif) {
    global.modo = "cpu";
    global.dificuldade = _dif;
    instance_create_depth(0, 0, 50, obj_jogo);
    instance_destroy();
};

montar();
