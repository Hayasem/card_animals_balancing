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
ultimo_escudo_atk = -10;   // turno do último escudo ganho atacando (na Fazenda, 1 a cada 2 turnos)
habitat    = "fazenda";
cura_habitat = "sempre";   // buff fixo da Fazenda: +1 HP no início do turno (sem a cura especial com 1 de HP)
descricao  = "Habitat: Fazenda (+1 HP por turno).\nInvestida: 1 de dano.\nLama: +1 escudo, max 3.\nNa Fazenda: atacar da +1 escudo (a cada 2 turnos).\nTrufa: 25/50/100% com 1/2/3 escudos.";

spr_arte          = spr_arte_porco;
spr_icone_habitat = spr_icone_fazenda;

acoes      = ["investida", "lama", "trufa"];
acao_icone = [spr_icone_investida, spr_icone_lama, spr_icone_trufa];
