/// obj_carta - Create
// Objeto PAI de todas as cartas de animal.
// Cada animal (obj_galinha, obj_porco...) herda daqui e só troca os valores.

tipo = "";           // "galinha", "porco", "vaca", "leite"... (a IA usa isso)
e_item = false;      // true = carta de item (não vai para o campo, é usada da mão)
spr_item = -1;       // desenho inteiro da carta de item
item_ox = 0;         // onde a carta começa dentro do sprite (terreno tem 4px de margem)
ultimo_chifrada = -10;   // turno da última Chifrada (cansaço da vaca)
bonus_dano = 0;          // dano extra no próximo ataque (leite na Fazenda, libélula)
mergulhado = false;      // sapo no brejo: não pode ser atacado
saiu_do_brejo = false;   // sapo saiu do brejo neste turno (fica exposto)
afundar = 0;             // animação de afundar no brejo (0..1)
esconde_estilo = "brejo";   // visual de "escondido": "brejo" (água) ou "mato" (vegetação)
veneno = 0;              // turnos de veneno restantes (1 de dano no início da vez)
lado = 0;            // 0 = jogador, 1 = inimigo
onde = "mao";        // "mao" ou "ativo"
nome = "Carta";
genero = "o";        // "o" ou "a" (para as mensagens: "Seu porco", "Sua galinha")
descricao = "";
hp_max = 1;
hp = 1;
dano_base = 0;
dano_atual = 0;
habitat = "";
cura_habitat = "sempre";   // "sempre" ou "hp1" (só cura quando está com 1 de HP)
escudo = 0;
escudo_max = 0;

// ações: cada animal define a lista e os ícones (uma aba por ação, até 3)
acoes = [];
acao_icone = [];

// peças visuais (cada animal troca as suas)
spr_arte          = spr_arte_galinha;
spr_icone_habitat = spr_icone_fazenda;

// posição / escala (a carta desliza até o alvo)
escala = 1.5;
escala_alvo = 1.5;
alvo_x = x;
alvo_y = y;
image_xscale = escala;
image_yscale = escala;
hover = false;
alpha = 1;
angulo = 0;          // inclinação (a mão fica em leque)
angulo_alvo = 0;
elevacao = 0;        // quanto a carta está "levantada" da mesa (afasta a sombra)
destaque = -1;       // cor do brilho em volta da carta (-1 = sem brilho)

// abas de ação
mostrar_abas = false;
aba_hover = -1;
aba_selecionada = -1;
aba_off    = [false, false, false];   // aba desabilitada
aba_num    = [-1, -1, -1];            // número na aba (-1 = nenhum)
aba_brilho = [false, false, false];   // aba brilhando (ex.: trufa garantida)

// animações (contadores em frames)
t = random(1000);
anim_squash = 0;   // achata e estica (de cima pra baixo)
anim_wave   = 0;   // distorção em onda
anim_flash  = 0;   // pisca branco ao tomar dano
anim_shake  = 0;   // tremida
anim_ataque = 0;   // bote na direção do alvo
ataque_dir  = 0;
anim_cor    = c_white; // pinta a carta de uma cor por um instante (lama, trufa)
anim_cor_t  = 0;
morrendo    = false;
anim_morte  = 0;

// ---------- desenho girado ----------
// A carta é desenhada peça por peça em "pixels da carta" (0..64 x 0..88).
// O ponto de giro é o pé da carta (32, 88). O Draw preenche dr_* antes de usar.
dr_px = 0; dr_py = 0;   // posição do pé da carta na tela
dr_ex = 1; dr_ey = 1;   // escala da carta
dr_ang = 0;
dr_c = 1; dr_s = 0;     // cosseno / seno do ângulo

desenhar = function(_spr, _sub, _left, _top, _w, _h, _lx, _ly, _ex, _ey, _cor, _a) {
    var _ox = (_lx - 32) * dr_ex;
    var _oy = (_ly - 88) * dr_ey;
    var _wx = dr_px + _ox * dr_c + _oy * dr_s;
    var _wy = dr_py - _ox * dr_s + _oy * dr_c;
    draw_sprite_general(_spr, _sub, _left, _top, _w, _h, _wx, _wy, _ex, _ey, dr_ang, _cor, _cor, _cor, _cor, _a);
};
