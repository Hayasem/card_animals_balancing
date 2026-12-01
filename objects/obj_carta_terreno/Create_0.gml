/// obj_carta_terreno - Create
// Carta de TERRENO na mão. Funciona como item: não gasta a ação e conta como o item do turno.
// O obj_jogo define qual terreno ela traz (terreno, nome e spr_item) logo depois de criar.
event_inherited();   // roda o Create do pai (obj_carta) primeiro

e_item    = true;
tipo      = "terreno";
terreno   = "pantano";
peca      = "";      // parte do terreno: "plantacao", "celeiro", "chiqueiro" / "brejo", "arvores", "mata"
nome_peca = "";
regiao    = [];      // pedaço do desenho que esta peça mostra em cores
nome      = "Terreno: Pantano";
genero    = "o";
spr_item  = spr_terreno_pantano;
item_ox   = 4;   // o sprite do terreno tem 4px de margem em volta da carta
descricao = "Peca de terreno. Junte as 3 partes na mao e clique\npara montar o terreno do SEU lado. Fazenda: Plantacao,\nCeleiro e Chiqueiro. Pantano: Brejo, Arvores e Mata\n(buffa so os seus animais desse habitat).\nNao gasta a acao: conta como o item do turno.\nTrocar de terreno devolve as 3 pecas do antigo\npara o meio do seu baralho (da para comprar de novo).";
