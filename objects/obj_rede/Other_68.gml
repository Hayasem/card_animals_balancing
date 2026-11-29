/// obj_rede - Async Networking
var _tipo = async_load[? "type"];
switch (_tipo) {

    case network_type_connect:              // (anfitrião) o amigo entrou na sala
        if (sock >= 0) break;               // só cabe 1 amigo
        sock = async_load[? "socket"];
        conectado = true;
        estado = "Amigo conectado!";
        // começa a partida: o anfitrião embaralha e manda os baralhos (no Create do obj_jogo)
        global.modo = "host";
        with (obj_menu) instance_destroy();
        if (!instance_exists(obj_jogo)) instance_create_depth(0, 0, 50, obj_jogo);
        break;

    case network_type_non_blocking_connect: // (convidado) resultado da conexão
        if (async_load[? "succeeded"]) {
            conectado = true;
            estado = "Conectado! Esperando o anfitriao comecar...";
        } else {
            estado = "Nao conectou. Confira o IP e se o amigo clicou em Hospedar sala.";
            fechar();
        }
        break;

    case network_type_disconnect:
        if (!conectado) break;
        conectado = false;
        sock = -1;
        if (instance_exists(obj_jogo)) {
            if (obj_jogo.fase != "fim") obj_jogo.desconectado = true;
        }
        else estado = "O amigo desconectou.";
        break;

    case network_type_data:
        var _buf = async_load[? "buffer"];
        buffer_seek(_buf, buffer_seek_start, 0);
        var _m = json_parse(buffer_read(_buf, buffer_string));
        if (_m.t == "inicio") {
            // (convidado) chegaram os baralhos: começa a partida
            global.modo = "cliente";
            global.baralhos_recebidos = _m;
            with (obj_menu) instance_destroy();
            if (!instance_exists(obj_jogo)) instance_create_depth(0, 0, 50, obj_jogo);
        } else if (instance_exists(obj_jogo)) {
            array_push(obj_jogo.fila_rede, _m);   // jogada do amigo: o obj_jogo repete na vez dele
        }
        break;
}
