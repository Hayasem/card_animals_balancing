/// obj_cobra - Create
event_inherited();   // roda o Create do pai (obj_carta) primeiro

tipo       = "cobra";
nome       = "Cobra";
genero     = "a";
hp_max     = 3;
hp         = 3;
dano_base  = 0;            // o Bote não dá dano na hora: o dano vem do veneno
habitat    = "pantano";
cura_habitat = "nenhuma";  // sem nenhuma cura: compensa na agressividade
esconde_estilo = "mato";
descricao  = "Habitat: Pantano. Sem cura.\nBote: envenena (1 de dano por 2 turnos).\nEsconder-se (so no Pantano): fica imune;\nao sair, o Bote vira emboscada (+1 de dano).";

spr_arte          = spr_arte_cobra;
spr_icone_habitat = spr_icone_pantano;

acoes      = ["bote", "esconder"];
acao_icone = [spr_icone_bote, spr_icone_esconder];
