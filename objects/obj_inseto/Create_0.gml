/// obj_inseto - Create
// Mosca ou libélula no espaço de apoio do sapo.
// O obj_jogo define "especie" e o sprite logo depois de criar.
lado = 0;
slot = 0;
especie = "mosca";
hp = 1;

t = random(100);
pop = 0;            // animação de aparecer (0 -> 1)
morrendo = false;   // derrubado ou comido: some
anim_m = 0;
fugindo = false;    // o sapo caiu: o inseto vai embora voando
anim_ataque = 0;    // bote do enxame
ataque_dir = 0;

image_xscale = global.ESC_APOIO;   // máscara do tamanho desenhado
image_yscale = global.ESC_APOIO;
