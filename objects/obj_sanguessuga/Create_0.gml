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
ultimo_sugar = -10;         // turno em que a Mordida sugou pela última vez (fora do Pântano suga 1 vez a cada 2 turnos)
descricao  = "Habitat: Pantano.\nMordida: o HP que tirar volta para ela (fora do\nPantano so 1 vez a cada 2 turnos). Acima de 3 HP\nvira sobrevida; com 2 ela EXPLODE: 6 de dano.\nDar a luz: gasta 1 de vida, filhote no apoio.\nCom 3 filhotes e sobrevida, eles atacam (2 de dano).\nSugar filhotes: mata os 3, +3 sobrevida e explode.";

spr_arte          = spr_arte_sanguessuga;
spr_icone_habitat = spr_icone_pantano;

// "sugar" ainda usa o ícone da mordida (falta desenhar um próprio)
acoes      = ["mordida", "dar_luz", "sugar"];
acao_icone = [spr_icone_mordida, spr_icone_dar_luz, spr_icone_mordida];
