/// obj_ovo - Step
t += 1;
if (pop < 1) pop = min(1, pop + 0.06);

if (quebrando) {
    anim_q += 1;
    if (anim_q >= 24) instance_destroy();
}
