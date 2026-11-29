/// obj_inseto - Step
t += 1;
if (pop < 1) pop = min(1, pop + 0.07);
if (anim_ataque > 0) anim_ataque -= 1;

if (morrendo) {
    anim_m += 1;
    if (anim_m >= 20) instance_destroy();
}

if (fugindo) {
    y -= 5;
    x += (slot - 1) * 3;
    if (y < -80) instance_destroy();
}
