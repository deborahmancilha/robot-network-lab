# Estratégia de testes

## Objetivos de qualidade

Verificar a infraestrutura de automação, a consistência entre uma busca HTTP real e sua apresentação e a reação do frontend a uma coleção vazia controlada e a remoção de produtos após HTTP 500 simulado. A comunicação HTTP é parte da evidência: o resultado visual é validado separadamente do status da resposta.

## Classificação e cobertura

| Suíte | Responsabilidade | Assertions | Tags |
| --- | --- | --- | --- |
| [Browser Smoke](../tests/smoke/browser_smoke.robot) | Diagnóstico local do Chromium e Browser Library. | URL igual a `about:blank`; setup e teardown sem falha. | `smoke` |
| [Network Baseline](../tests/network/network_baseline.robot) | Integração real entre frontend e API pública. | Status 200, título da busca, total informado igual ao total da API e produtos renderizados iguais ao tamanho de `data`. | `integration`, `network`, `external` |
| [Network Mocking](../tests/network/network_mocking.robot) | Reação do frontend a resposta simulada. | Status 200, total 0, `data` vazio, título, texto de zero resultados e nenhum produto renderizado. | `network`, `mocking`, `external` |
| [Network Resilience](../tests/network/network_resilience.robot) | Fault Injection HTTP 500. | Status 500 e zero produtos renderizados após carregamento inicial com produtos. | `network`, `mocking`, `resilience`, `external` |

O baseline não fixa uma quantidade de produtos do banco público. O mocking pode fixar zero porque sua fixture define essa precondição. Ele não verifica o processamento real da busca no backend. Esses testes têm responsabilidades complementares, sem substituir testes completos da API ou cobertura funcional da aplicação.

## Riscos explorados

- Infraestrutura incapaz de criar ou fechar Browser, Context e Page.
- Captura de uma resposta diferente da busca pretendida.
- Resposta HTTP com status inesperado.
- Divergência entre o total da API e o texto informado na página.
- Divergência entre o tamanho da página da API e a quantidade renderizada.
- Permanência de produtos anteriores após uma resposta vazia ou uma falha HTTP 500.
- Condições de corrida entre clique, recebimento da resposta e atualização da interface.

A contagem não comprova identidade, ordem ou atributos dos produtos. Uma lista incorreta com a quantidade correta pode passar.

## Observação e interceptação

A observação usa `Promise To` com `Wait For Response` antes do clique e recupera o resultado com `Wait For`. O matcher exige endpoint exato, método `QUERY` e payload JSON com `q` igual a `hammer`. O status é validado separadamente.

A interceptação usa `Mock Responses` com matcher de URL, fixture JSON, status 200 ou 500 conforme o cenário, `times=1` e `on=Page`. Essa regra não filtra método ou payload. O registro da regra e sua aplicação são evidências diferentes: a aplicação é confirmada pelo evento `Route rule … ran for QUERY …/products/search` no log da Browser.

Não há esperas fixas. A visibilidade do título e as assertions da interface verificam a apresentação após a resposta. A sequência operacional está detalhada na [arquitetura](architecture.md).

## Dados e isolamento

O baseline usa dados reais e mutáveis da Toolshop. O valor esperado para o total vem de `response.body[total]`; a quantidade da página vem do tamanho de `response.body[data]`. Não se exige igualdade entre esses dois valores, pois a busca pode ser paginada.

O mocking utiliza [empty_search.json](../fixtures/empty_search.json), com `total=0` e `data=[]`. Os metadados representam uma primeira página vazia. A fixture controla somente a resposta interceptada; aplicação, recursos estáticos e carregamento inicial continuam externos.

O HTTP 500 utiliza [internal_server_error.json](../fixtures/internal_server_error.json), com uma mensagem simulada. O cenário não exige estrutura de coleção nesse corpo e não valida seu conteúdo; verifica o status e a remoção dos produtos anteriores. Não comprova recuperação ou comunicação adequada do erro. O [RNL-001](findings.md#rnl-001) registra a observação exploratória de apresentação da falha como ausência de resultados.

Cada teste cria seus próprios recursos do navegador. O teardown explícito fecha o Browser; a regra também termina pelo consumo de uma ocorrência ou fechamento da Page. Promises e respostas são locais e passadas explicitamente. Os testes não dependem de valores produzidos por testes anteriores.

## Critérios de aprovação

Uma execução é aprovada quando todos os cenários selecionados e seus setups e teardowns passam e o processo retorna código `0`. O XML e o log devem preservar as assertions previstas. Para comprovar o mecanismo de mocking, inspeciona-se também o evento de aplicação da regra no `playwright-log.txt`.

Um status HTTP 200 isolado não basta. Uma suíte sem testes selecionados tampouco constitui evidência de aprovação dos cenários pretendidos. A seleção por tags foi verificada historicamente com três testes. Após a inclusão do HTTP 500, as declarações atuais das suítes definem os seguintes conjuntos; essa matriz expandida não foi reexecutada nesta atualização documental:

| Tag | Conjunto esperado |
| --- | --- |
| `smoke` | Somente Browser Smoke. |
| `integration` | Somente Network Baseline. |
| `mocking` | Network Mocking e Network Resilience. |
| `resilience` | Somente Network Resilience. |
| `network` | Baseline, Mocking e Resilience. |
| `external` | Classifica Baseline, Mocking e Resilience. |

Os comandos operacionais estão no [setup](setup.md). A tag `resilience` classifica o experimento HTTP 500, sem implicar recuperação completa.

## Evidências e preservação durante a refatoração

O Robot gera `output.xml`, `log.html` e `report.html`; a Browser registra eventos em `playwright-log.txt`. Os artefatos ficam em `results/`, fora do versionamento. Uma execução no mesmo diretório pode substituir os arquivos; a referência histórica da refatoração usa `results/refactor_stage_6` (3 aprovados). A referência atual usa `results/http500_review/combined` (4 aprovados, código `0`, setups e teardowns aprovados), com HTTP 500 também aprovado individualmente. Os logs confirmam a aplicação da regra `QUERY` e a captura de status 500.

As etapas anteriores verificaram execuções individuais, conjuntas e seleção por tags. A ordem das keywords nativas foi comparada pelos XMLs antes e depois da composição em BDD. As assertions de status, total, tamanho de `data`, título e quantidade renderizada foram preservadas. A configuração com headless foi verificada durante a extração do ciclo de vida; a referência final utiliza o padrão visível.

Os resultados e procedimentos de cada experimento estão em [experiments.md](experiments.md). Esse registro distingue expectativas obrigatórias de valores observados.

## Limitações e itens planejados

- Uma busca por `hammer` e uma única página de resultados; sem navegação pela paginação.
- Ausência de verificação do conteúdo completo dos produtos e do schema da API.
- Dependência da disponibilidade e do contrato da aplicação pública, inclusive no mocking parcial.
- Chromium no Windows com PowerShell como ambiente validado; Linux e outros navegadores não verificados.
- Dependências Python diretas fixadas, mas dependências transitivas sem lock integral.
- Mensagens internas após fechamento do Browser, sem impacto funcional observado; diagnóstico no [setup](setup.md).

Fault Injection HTTP 500 está implementado e validado no escopo de status e remoção dos produtos. Comunicação de erro, Error Recovery, latência, falhas de conexão, Docker, integração contínua e paralelização não estão implementados como cobertura automatizada. São possíveis evoluções, sem evidência de cobertura atual.
