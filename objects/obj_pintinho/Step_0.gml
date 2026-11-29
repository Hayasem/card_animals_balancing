/// obj_pintinho - Step
t += 1;
if (pop < 1) pop = min(1, pop + 0.06);

// a galinha caiu: o pintinho sai correndo do tabuleiro
if (fugindo) {
    x += (slot == 0) ? -7 : 7;
    if (x < -40 || x > room_width + 40) instance_destroy();
}
