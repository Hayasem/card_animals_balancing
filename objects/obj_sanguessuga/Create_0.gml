/// obj_sanguessuga - Create
event_inherited();   // roda o Create do pai (obj_carta) primeiro

tipo       = "sanguessuga";
nome       = "Sanguessuga";
genero     = "a";
hp_max     = 3;
hp         = 3;
dano_base  = 1;
habitat    = "pantano";
cura_habitat = "nenhuma";   // a cura dela vem da Mordida
SOBREVIDA_MAX = 2;          // com 2 de sobrevida (5 de vida) ela explode
descricao  = "Habitat: Pantano.\nMordida: o HP que tirar do animal volta para ela.\nAcima de 3 HP vira sobrevida; com 2 ela EXPLODE:\n6 de dano (1 em alvo escondido) e morre.\nDar a luz: um filhote no apoio.\nNo Pantano: cada sobrevida ganha traz um filhote.\nDepois de um filhote, 1 turno de descanso.";

spr_arte          = spr_arte_sanguessuga;
spr_icone_habitat = spr_icone_pantano;

acoes      = ["mordida", "dar_luz"];
acao_icone = [spr_icone_mordida, spr_icone_dar_luz];
