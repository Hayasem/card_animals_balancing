/// obj_galinha - Create
event_inherited();   // roda o Create do pai (obj_carta) primeiro

tipo      = "galinha";
nome      = "Galinha";
genero    = "a";
hp_max    = 3;
hp        = 3;
dano_base = 1;
habitat   = "fazenda";
descricao = "Habitat: Fazenda (+1 HP por turno).\nBicada: 1 de dano (+1 por pintinho).\nBotar ovo: com vida cheia, custa 1 HP\n(na Fazenda, de graca).";

cura_habitat = "sempre";

spr_arte          = spr_arte_galinha;
spr_icone_habitat = spr_icone_fazenda;

acoes      = ["bicada", "botar_ovo"];
acao_icone = [spr_icone_bicada, spr_icone_ovo];
