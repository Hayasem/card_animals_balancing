/// obj_filhote - Create
// Filhote de sanguessuga no espaço de apoio.
// Se passar a vez do inimigo sem ser atacado, suga 1 de SOBREVIDA da mãe
// e se joga no inimigo, explodindo com 1 de dano.
lado = 0;
slot = 0;
turno_nasceu = 0;
hp = 1;

t = random(100);
pop = 0;            // animação de aparecer (0 -> 1)
morrendo = false;   // atacado: some
anim_m = 0;
fugindo = false;    // a mãe caiu: ele vai embora rastejando
alvo = noone;       // explodindo: animal inimigo que vai levar o dano
espera_explodir = 0;   // atraso antes de começar (vários filhotes vão um de cada vez)
anim_exp = 0;          // animação: incha (0..20) e se joga (20..34)
alvo_x = 0;
alvo_y = 0;

image_xscale = global.ESC_APOIO;   // máscara do tamanho desenhado
image_yscale = global.ESC_APOIO;
