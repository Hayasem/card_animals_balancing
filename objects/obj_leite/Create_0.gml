/// obj_leite - Create
// Carta de ITEM: fica na mão e é usada no seu animal em campo.
event_inherited();   // roda o Create do pai (obj_carta) primeiro

e_item    = true;
tipo      = "leite";
nome      = "Balde de Leite";
genero    = "o";
spr_item  = spr_item_leite;
descricao = "Item (some ao usar).\nCura 1 HP do seu animal em campo.\nCom a Fazenda em campo, tambem da\n+1 de dano no proximo ataque dele.\nNao gasta a acao: 1 item por turno, antes de agir.";
