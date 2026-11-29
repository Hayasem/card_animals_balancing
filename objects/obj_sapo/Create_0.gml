/// obj_sapo - Create
event_inherited();   // roda o Create do pai (obj_carta) primeiro

tipo       = "sapo";
nome       = "Sapo";
genero     = "o";
hp_max     = 3;
hp         = 3;
dano_base  = 1;
habitat    = "pantano";
cura_habitat = "nenhuma";
descricao  = "Habitat: Pantano (brejo: mergulha e sai).\nLinguada: 1 de dano.\nCoaxar: chama mosca ou libelula (50%).\nComer (gratis, antes de agir): clique nos seus\ninsetos. Mosca +1 HP, libelula +1 de dano.";

spr_arte          = spr_arte_sapo;
spr_icone_habitat = spr_icone_pantano;

// Comer não é uma aba: é de graça, clicando direto nos insetos do apoio
acoes      = ["linguada", "coaxar"];
acao_icone = [spr_icone_linguada, spr_icone_coaxar];
