/// obj_menu - Draw GUI
var _creme  = make_color_rgb(226, 190, 145);
var _escuro = make_color_rgb(27, 20, 32);
var _cx = room_width / 2;

// fundo: a mesa, escurecida
draw_sprite_ext(spr_mesa, 0, 0, 0, 2, 2, 0, c_white, 1);
draw_sprite_ext(spr_feltro, 0, 760, 24, 2.5, 2.5, 0, c_white, 1);
draw_set_alpha(0.7);
draw_set_color(c_black);
draw_rectangle(0, 0, room_width, room_height, false);
draw_set_alpha(1);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// título
var _s = (3.2 + sin(t * 0.04) * 0.08) * K;
draw_set_color(_escuro);
draw_text_transformed(_cx + 4, 134 * K, "CARTAS DE ANIMAIS", _s, _s, 0);
draw_set_color(_creme);
draw_text_transformed(_cx, 130 * K, "CARTAS DE ANIMAIS", _s, _s, 0);
draw_set_color(make_color_rgb(160, 130, 100));
var _sub = "";
switch (tela) {
    case "jogar":    _sub = "Como voce quer jogar?"; break;
    case "cpu":      _sub = "Escolha a dificuldade"; break;
    case "hospedar": _sub = "Hospedar sala"; break;
    case "entrar":   _sub = "Entrar na sala"; break;
    default:         _sub = "prototipo"; break;
}
draw_text_transformed(_cx, 200 * K, _sub, 1.5 * K, 1.5 * K, 0);

// textos de cada tela
draw_set_color(_creme);
if (tela == "cpu") {
    var _dica = "";
    if (botao_hover == "facil")   _dica = "A CPU escolhe as acoes quase ao acaso.";
    if (botao_hover == "normal")  _dica = "A CPU joga com regras simples.";
    if (botao_hover == "dificil") _dica = "A CPU escolhe o animal certo contra o seu,\nmira melhor e usa terreno e leite na hora certa.";
    draw_text_transformed(_cx, 600 * K, _dica, K, K, 0);
}
if (tela == "hospedar") {
    draw_text_ext_transformed(_cx, 330 * K, obj_rede.estado, 22, 900, K, K, 0);
    draw_set_color(make_color_rgb(180, 160, 130));
    draw_text_ext_transformed(_cx, 440 * K, "Passe o seu IP para o amigo (porta " + string(obj_rede.PORTA) + ").\nNa mesma rede (Wi-Fi): o IPv4 que aparece ao rodar 'ipconfig' no Prompt de Comando.\nPela internet: o IP que aparece no Radmin VPN / ZeroTier / Tailscale (os dois na mesma rede do programa).\nPara testar sozinho: abra o jogo duas vezes e entre em 127.0.0.1.", 22, 1000, K, K, 0);
}
if (tela == "entrar") {
    draw_text_transformed(_cx, 290 * K, "IP do amigo que hospedou a sala (Ctrl+V cola, Ctrl+C copia):", K, K, 0);
    // campo de texto
    draw_set_color(_escuro);
    draw_roundrect_ext(_cx - 200 * K, 320 * K, _cx + 200 * K, 370 * K, 8, 8, false);
    draw_set_color(_creme);
    draw_roundrect_ext(_cx - 200 * K, 320 * K, _cx + 200 * K, 370 * K, 8, 8, true);
    var _cursor = ((t div 30) mod 2 == 0) ? "|" : " ";
    draw_text_transformed(_cx, 345 * K, ip_texto + _cursor, 1.5 * K, 1.5 * K, 0);
    draw_set_color(make_color_rgb(200, 170, 130));
    draw_text_ext_transformed(_cx, 400 * K, obj_rede.estado, 22, 900, K, K, 0);
}

// botões
for (var _i = 0; _i < array_length(botoes); _i++) {
    var _b = botoes[_i];
    var _h = (botao_hover == _b.id);
    draw_set_color(_escuro);
    draw_roundrect_ext(_b.x + 3, _b.y + 4, _b.x + _b.w + 3, _b.y + _b.h + 4, 10, 10, false);
    draw_set_color(_h ? make_color_rgb(116, 74, 44) : make_color_rgb(78, 48, 30));
    draw_roundrect_ext(_b.x, _b.y, _b.x + _b.w, _b.y + _b.h, 10, 10, false);
    draw_set_color(_h ? c_yellow : _creme);
    draw_roundrect_ext(_b.x, _b.y, _b.x + _b.w, _b.y + _b.h, 10, 10, true);
    var _txt_b = (_b.id == "tela") ? (window_get_fullscreen() ? "Janela (F11)" : "Tela cheia (F11)") : _b.txt;
    draw_text_transformed(_b.x + _b.w / 2, _b.y + _b.h / 2, _txt_b, 1.4 * K, 1.4 * K, 0);
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
