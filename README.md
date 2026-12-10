# Z-CODE

Projeto Lua para identificar Matchas Espelhados que estejam presentes e acessíveis no Workspace da experiência autorizada.

## Estrutura

- `src/Config.lua`: palavras-chave, cores e limites.
- `src/ObjectRegistry.lua`: registro dos objetos identificados.
- `src/ObjectScanner.lua`: varredura inicial dos descendentes do Workspace.
- `src/ESP.lua`: destaque visual com `HighlightDepthMode.Occluded`, respeitando a oclusão.
- `src/EventManager.lua`: acompanha objetos adicionados/removidos.
- `src/Theme.lua`: paleta visual.
- `src/Main.lua`: interface e inicialização.

## Configuração

Ajuste `TargetKeywords` em `src/Config.lua` para corresponder aos nomes reais usados pelos desenvolvedores. O scanner procura correspondência parcial e diferencia maiúsculas/minúsculas de forma insensível.

## Escopo e limitações

O scanner percorre somente instâncias replicadas e acessíveis no Workspace do cliente. O destaque usa modo **Occluded**, portanto não tenta desenhar através de paredes. Não há teleporte, coleta automática, leitura de dados privados ou tentativa de contornar proteções.

Os arquivos estão organizados como módulos Lua. A inicialização exige que os módulos estejam disponíveis no mesmo ambiente de execução; `Main.lua` usa `require` sobre a pasta do projeto. A forma de empacotar/fornecer módulos depende do ambiente autorizado fornecido pelos desenvolvedores.

## Encerramento

O botão **Fechar** desconecta eventos, remove os destaques e destrói a interface.
