# Z-CODE

Projeto Lua para identificar Matchas Espelhados presentes e acessíveis no Workspace da experiência autorizada.

## Ponto de entrada

- `ZCode.lua`: bundle independente com scanner, registro, eventos, destaque visual e painel. É o arquivo principal para execução no ambiente autorizado.

## Módulos-fonte

A pasta `src/` mantém a separação lógica do planejamento:

- `Config.lua`: palavras-chave, cores e opções.
- `ObjectRegistry.lua`: registro dos objetos identificados.
- `ObjectScanner.lua`: varredura inicial do Workspace.
- `ESP.lua`: destaque visual.
- `EventManager.lua`: acompanha objetos adicionados/removidos.
- `Theme.lua`: paleta visual.
- `Main.lua`: referência da inicialização modular.

## Configuração

Edite `Config.Keywords` no início de `ZCode.lua` para corresponder aos nomes reais usados na experiência (por exemplo, `matcha` ou `matcha_espelhado`).

## Comportamento e limites

- Varre somente instâncias replicadas e acessíveis no `Workspace` do cliente.
- Usa `HighlightDepthMode.Occluded`: o destaque respeita a oclusão e não desenha através de paredes.
- Não inclui teleporte, coleta automática, leitura de dados privados ou tentativa de contornar proteções.
- O painel permite atualizar a varredura, ligar/desligar o destaque e fechar, removendo os eventos e instâncias criadas.

## Interface

O painel usa identidade escura com acento vermelho, pode ser arrastado pela barra superior e informa a quantidade de Matchas identificados.
