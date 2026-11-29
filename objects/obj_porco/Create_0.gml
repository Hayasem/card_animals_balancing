/// obj_porco - Create
event_inherited();   // roda o Create do pai (obj_carta) primeiro

tipo       = "porco";
nome       = "Porco";
genero     = "o";
hp_max     = 3;
hp         = 3;
dano_base  = 1;
escudo     = 0;
escudo_max = 3;
habitat    = "fazenda";
cura_habitat = "hp1";   // na Fazenda só cura quando está com 1 de HP
descricao  = "Habitat: Fazenda (cura 1 HP quando esta com 1 HP).\nInvestida: 1 de dano.\nLama: +1 escudo (+2 na Fazenda), max 3.\nTrufa: 25/50/100% com 1/2/3 escudos.";

spr_arte          = spr_arte_porco;
spr_icone_habitat = spr_icone_fazenda;

acoes      = ["investida", "lama", "trufa"];
acao_icone = [spr_icone_investida, spr_icone_lama, spr_icone_trufa];
