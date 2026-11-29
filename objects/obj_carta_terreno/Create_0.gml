/// obj_carta_terreno - Create
// Carta de TERRENO na mão. Funciona como item: não gasta a ação e conta como o item do turno.
// O obj_jogo define qual terreno ela traz (terreno, nome e spr_item) logo depois de criar.
event_inherited();   // roda o Create do pai (obj_carta) primeiro

e_item    = true;
tipo      = "terreno";
terreno   = "pantano";
nome      = "Terreno: Pantano";
genero    = "o";
spr_item  = spr_terreno_pantano;
item_ox   = 4;   // o sprite do terreno tem 4px de margem em volta da carta
descricao = "Coloca/troca o terreno em campo (vale para os dois lados).\nLibera quando voce perder o 1o animal.\nUma vez por partida: ao usar, a outra carta\nde terreno sai do jogo. O terreno novo\nfica enraizado por 3 turnos.";
