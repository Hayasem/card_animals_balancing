/// obj_vaca - Create
event_inherited();   // roda o Create do pai (obj_carta) primeiro

tipo       = "vaca";
nome       = "Vaca";
genero     = "a";
hp_max     = 3;
hp         = 3;
dano_base  = 2;
habitat    = "fazenda";
cura_habitat = "sempre";   // buff fixo da Fazenda: +1 HP no início do turno
alimentada = false;        // Chifrada e Dar leite só depois de Pastar (e gastam o pasto)
descricao  = "Habitat: Fazenda (+1 HP por turno).\nPastar: +1 HP e fica alimentada.\nAlimentada, escolhe UM: Chifrada (2 de dano)\nou Dar leite (Balde de Leite na mao).\nDepois precisa pastar de novo.";

spr_arte          = spr_arte_vaca;
spr_icone_habitat = spr_icone_fazenda;

acoes      = ["chifrada", "pastar", "dar_leite"];
acao_icone = [spr_icone_chifrada, spr_icone_pastar, spr_icone_leite];
