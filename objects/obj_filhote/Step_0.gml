/// obj_filhote - Step
t += 1;
if (pop < 1) pop = min(1, pop + 0.07);

if (morrendo) {
    anim_m += 1;
    if (anim_m >= 20) instance_destroy();
    exit;
}

if (fugindo) {
    x += (slot - 1) * 2 + ((lado == 0) ? -1 : 1);
    y += (lado == 0) ? 3 : -3;
    if (y < -80 || y > room_height + 200) instance_destroy();
    exit;
}

// explosão: espera a vez dele, incha, se joga e estoura no alvo
if (alvo != noone) {
    if (espera_explodir > 0) {
        espera_explodir -= 1;
        exit;
    }
    anim_exp += 1;
    if (anim_exp == 30) {
        obj_jogo.impacto_filhote(id);
    }
    if (anim_exp >= 34) instance_destroy();
}
