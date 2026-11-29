/// obj_carta - Step
t += 1;

// desliza suavemente até a posição e escala que o obj_jogo definiu
x = lerp(x, alvo_x, 0.18);
y = lerp(y, alvo_y, 0.18);
escala = lerp(escala, escala_alvo, 0.18);
angulo = lerp(angulo, angulo_alvo, 0.18);
image_xscale = escala;   // mantém a máscara de colisão do tamanho da carta
image_yscale = escala;

// na mão quem decide o hover é o obj_jogo (as cartas se sobrepõem no leque)
if (onde != "mao") {
    hover = visible && !morrendo && point_in_rectangle(mouse_x, mouse_y, x, y, x + 64 * escala, y + 88 * escala);
}

if (anim_squash > 0) anim_squash -= 1;
if (anim_wave   > 0) anim_wave   -= 1;
if (anim_flash  > 0) anim_flash  -= 1;
if (anim_shake  > 0) anim_shake  -= 1;
if (anim_ataque > 0) anim_ataque -= 1;
if (anim_cor_t  > 0) anim_cor_t  -= 1;
afundar = lerp(afundar, mergulhado ? 1 : 0, 0.12);

if (morrendo) {
    anim_morte += 1;
    alpha = max(0, 1 - anim_morte / 40);
    anim_wave = 36;
    if (anim_morte >= 40) instance_destroy();
}
