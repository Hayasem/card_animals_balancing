/// obj_rede - Create
// Conexão com o amigo (TCP, porta 6510).
// O anfitrião abre a sala (servidor); o convidado conecta pelo IP.
// As mensagens são textos JSON: o anfitrião manda os baralhos no começo,
// e depois cada lado manda as próprias jogadas (o outro repete igual).
PORTA = 6510;
servidor = -1;     // socket do servidor (só o anfitrião)
sock = -1;         // socket usado para conversar com o outro jogador
conectado = false;
estado = "";       // texto mostrado no menu
network_set_config(network_config_connect_timeout, 5000);

hospedar = function() {
    fechar();
    servidor = network_create_server(network_socket_tcp, PORTA, 1);
    if (servidor < 0) {
        estado = "Nao deu para abrir a sala na porta " + string(PORTA) + ".\nTem outro jogo hospedando nesta maquina?";
        return false;
    }
    estado = "Sala aberta! Esperando o amigo entrar...";
    return true;
};

entrar = function(_ip) {
    fechar();
    sock = network_create_socket(network_socket_tcp);
    if (network_connect_async(sock, _ip, PORTA) < 0) {
        estado = "Nao foi possivel conectar em " + _ip;
        fechar();
        return false;
    }
    estado = "Conectando em " + _ip + "...";
    return true;
};

enviar_msg = function(_msg) {
    if (sock < 0 || !conectado) return;
    var _txt = json_stringify(_msg);
    var _buf = buffer_create(string_byte_length(_txt) + 1, buffer_fixed, 1);
    buffer_write(_buf, buffer_string, _txt);
    network_send_packet(sock, _buf, buffer_tell(_buf));
    buffer_delete(_buf);
};

fechar = function() {
    if (sock >= 0) network_destroy(sock);
    if (servidor >= 0) network_destroy(servidor);
    sock = -1;
    servidor = -1;
    conectado = false;
};
