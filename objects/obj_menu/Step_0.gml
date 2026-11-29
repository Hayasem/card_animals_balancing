/// obj_menu - Step
t += 1;

// campo de IP: aceita números, letras, ponto, dois-pontos e traço
if (tela == "entrar") {
    var _txt = "";
    for (var _i = 1; _i <= string_length(keyboard_string); _i++) {
        var _ch = string_char_at(keyboard_string, _i);
        if (string_pos(_ch, "0123456789.:-abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ") > 0) _txt += _ch;
    }
    ip_texto = string_copy(_txt, 1, 40);
    keyboard_string = ip_texto;
    if (keyboard_check_pressed(vk_enter) && ip_texto != "") obj_rede.entrar(ip_texto);
}

botao_hover = "";
for (var _i = 0; _i < array_length(botoes); _i++) {
    var _b = botoes[_i];
    if (point_in_rectangle(mouse_x, mouse_y, _b.x, _b.y, _b.x + _b.w, _b.y + _b.h)) botao_hover = _b.id;
}

if (mouse_check_button_pressed(mb_left) && botao_hover != "") {
    switch (botao_hover) {
        case "jogar":    ir_para("jogar"); break;
        case "sair":     game_end(); break;
        case "cpu":      ir_para("cpu"); break;
        case "facil":    jogar_cpu(0); break;
        case "normal":   jogar_cpu(1); break;
        case "dificil":  jogar_cpu(2); break;
        case "hospedar":
            obj_rede.hospedar();
            ir_para("hospedar");   // mostra "esperando" ou o erro
            break;
        case "entrar":   obj_rede.estado = ""; ir_para("entrar"); break;
        case "conectar": if (ip_texto != "") obj_rede.entrar(ip_texto); break;
        case "cancelar": obj_rede.fechar(); obj_rede.estado = ""; ir_para("jogar"); break;
        case "voltar":   ir_para((tela == "cpu") ? "jogar" : "principal"); break;
    }
}
if (keyboard_check_pressed(vk_escape) && tela != "principal") {
    if (tela == "hospedar" || tela == "entrar") obj_rede.fechar();
    ir_para((tela == "jogar") ? "principal" : "jogar");
}
