/// obj_vaca - Create
event_inherited();   // roda o Create do pai (obj_carta) primeiro

tipo       = "vaca";
nome       = "Vaca";
genero     = "a";
hp_max     = 3;
hp         = 3;
dano_base  = 2;
habitat    = "fazenda";
cura_habitat = "nenhuma";   // o bônus da Fazenda está no leite
descricao  = "Habitat: Fazenda.\nChifrada: 2 de dano (nao pode em 2 turnos seguidos).\nPastar: +1 HP.\nDar leite: gera um Balde de Leite na mao.\n(Vida cheia; na Fazenda basta 2 de vida.)";

spr_arte          = spr_arte_vaca;
spr_icone_habitat = spr_icone_fazenda;

acoes      = ["chifrada", "pastar", "dar_leite"];
acao_icone = [spr_icone_chifrada, spr_icone_pastar, spr_icone_leite];
