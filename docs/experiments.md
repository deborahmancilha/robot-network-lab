# Experimentos técnicos

Registros dos comportamentos implementados e dos procedimentos para reproduzi-los. A preparação está no [setup](setup.md), as responsabilidades na [arquitetura](architecture.md) e os critérios gerais na [estratégia de testes](test-strategy.md).

## Referência histórica da refatoração

A execução conjunta ao final da refatoração, anterior à inclusão do HTTP 500, utilizou os padrões do projeto no Windows com PowerShell, Python 3.12.10, Robot Framework 7.5.1, Browser 21.1.1 e Chromium visível:

```powershell
python -m robot --outputdir results/refactor_stage_6 tests
$LASTEXITCODE
```

| Evidência | Resultado obtido |
| --- | --- |
| Data da execução | 29/12/2026, conforme `output.xml`. |
| Total | 3 testes aprovados, 0 reprovados e 0 ignorados. |
| Código de saída | `0`, capturado após a execução. |
| Setups e teardowns | Aprovados nos três testes. |
| Artefatos | `output.xml`, `log.html`, `report.html` e `playwright-log.txt` em `results/refactor_stage_6`. |

Os artefatos são locais, ignorados pelo Git e podem ser substituídos por nova execução no mesmo diretório. As tabelas registram a evidência observada, sem prometer disponibilidade contínua da aplicação pública.

## Referência atual — quatro cenários

A revisão do Fault Injection ampliou a cobertura oficial para quatro testes. Em **30/12/2026**, conforme os XMLs, o cenário de HTTP 500 passou individualmente e a suíte completa registrou **4 aprovados, 0 reprovados e 0 ignorados**, com código de saída `0` e todos os setups e teardowns aprovados.

```powershell
python -m robot --outputdir results/http500_review/individual tests/network/network_resilience.robot
python -m robot --outputdir results/http500_review/combined tests
$LASTEXITCODE
```

Os artefatos dessa revisão estão em `results/http500_review/individual` e `results/http500_review/combined`. Essa referência não substitui os registros históricos de três testes em `results/refactor_stage_6`. A classificação atual por tags está no [setup](setup.md).

## Smoke — funcionamento do ambiente web

**Implementação:** [browser_smoke.robot](../tests/smoke/browser_smoke.robot). **Tag:** `smoke`.

### Objetivo e precondições

Verificar a criação de Browser, Context e Page e o encerramento explícito dos recursos. Requer a instalação da Browser e a preparação do Chromium; não requer acesso à Toolshop durante o teste.

### Comportamento e dados

O setup abre `about:blank`. O teste verifica a igualdade da URL. O teardown fecha o Browser, seus contexts e pages. Não há fixture nem tráfego da aplicação sob teste.

### Procedimento

Com a `.venv` ativada, na raiz do repositório:

```powershell
python -m robot --outputdir results/smoke tests/smoke/browser_smoke.robot
$LASTEXITCODE
```

### Resultado esperado e evidência

Espera-se um teste aprovado, URL `about:blank`, teardown aprovado e código `0`. Na referência final, o cenário, o setup e o teardown registraram `PASS`.

### Limitações

Não comprova acesso externo, comunicação com API, renderização de produtos ou comportamento da aplicação. O modo padrão é visível; headless foi verificado anteriormente durante a extração do ciclo de vida, sem constituir cobertura de outros navegadores.

## CT01 — Network Baseline na busca de produtos

**Implementação:** [network_baseline.robot](../tests/network/network_baseline.robot). **Tags:** `integration`, `network`, `external`.

### Objetivo e precondições

Verificar uma busca real por `hammer` e a consistência entre a resposta HTTP e a interface. Requer aplicação e API públicas disponíveis e alinhadas com `BASE_URL` e `API_BASE_URL`.

### Comportamento e dados

O cenário aguarda o primeiro produto visível e preenche o termo. O step de busca registra a promise antes do clique e retorna a resposta capturada ao cenário. Não há interceptação no CT01.

| Critério de identificação | Valor |
| --- | --- |
| Endpoint padrão | `https://api.practicesoftwaretesting.com/products/search`, construído a partir de `API_BASE_URL`. |
| Método | `QUERY`. |
| Payload da requisição | Corpo JSON com `q` igual a `hammer`. |
| Status esperado | `200`, validado após a captura. |

A Network Layer constrói a arrow function com valores serializados em JSON. Ela exige simultaneamente URL exata, método e termo. `Promise To` inicia `Wait For Response`, com timeout padrão de `15s`; o Page Object submete a busca; `Wait For` recupera o resultado. A apresentação é verificada depois, separadamente da comunicação HTTP.

### Assertions obrigatórias

| Verificação | Expectativa |
| --- | --- |
| Status | `200`. |
| Título | `Searched for: hammer`. |
| Total apresentado | Texto composto a partir de `response.body[total]`. |
| Produtos renderizados | Contagem igual ao tamanho de `response.body[data]`. |

O total da busca e a quantidade da página são conceitos distintos. O teste não exige que sejam iguais e não fixa seis produtos.

### Procedimento

```powershell
python -m robot --outputdir results/network_baseline tests/network/network_baseline.robot
$LASTEXITCODE
```

Resultado esperado: um teste aprovado, todas as assertions e o teardown aprovados, código `0`.

### Evidências disponíveis

Na referência final, o CT01 registrou `PASS`, status HTTP `200`, total observado de **6**, página com **6** itens e texto `6 products found for 'hammer'`. A assertion de quantidade renderizada passou. Esses números descrevem a execução de referência; outros totais podem ser válidos se API e interface permanecerem consistentes.

As evidências estão no teste correspondente de `results/refactor_stage_6/output.xml` e no log HTML da mesma execução.

### Limitações

- Valida somente a página de resultados recebida; não navega pela paginação nem soma todas as páginas.
- Compara título, texto e contagens; não verifica identidade, ordem ou atributos de cada produto.
- Não valida o schema completo, termos alternativos, caracteres especiais ou ausência de resultados reais.
- Está sujeito a alterações do banco, contrato, DOM e disponibilidade da aplicação pública.
- Não modifica respostas nem simula falhas ou latência.

## Network Mocking — coleção vazia

**Implementação:** [network_mocking.robot](../tests/network/network_mocking.robot). **Tags:** `network`, `mocking`, `external`.

### Objetivo e precondições

Verificar a reação do frontend a uma resposta de busca vazia conhecida. Requer o carregamento real da aplicação e dos produtos iniciais; a independência é restrita aos dados da resposta interceptada.

### Comportamento e dados

A [fixture empty_search.json](../fixtures/empty_search.json) representa uma primeira página vazia: `total=0`, `data=[]` e metadados de paginação correspondentes.

A ordem implementada é:

1. Aguardar produtos e preencher `hammer`.
2. Registrar `Mock Responses` para a URL de busca, status `200`, fixture, `times=1` e `on=Page`.
3. Registrar a promise de `Wait For Response` com URL, método `QUERY` e payload.
4. Clicar pelo Page Object e aguardar a promise com `Wait For`.
5. Validar resposta e interface.

A interceptação usa matcher de URL, sem filtrar método ou payload. A observação mantém esses critérios adicionais. O mock retorna o ID da regra; o cenário não o utiliza para remoção manual. A regra termina ao consumir a ocorrência ou quando a Page é fechada no teardown.

### Assertions obrigatórias

| Verificação | Expectativa fixa |
| --- | --- |
| Status HTTP | `200`. |
| Total da resposta | `0`. |
| Tamanho de `data` | `0`. |
| Título | `Searched for: hammer`. |
| Texto informativo | `0 products found for 'hammer'`. |
| Produtos renderizados | `0`. |

Os zeros são expectativas obrigatórias porque a fixture controla os dados. Ao contrário do CT01, não são valores derivados de um banco público mutável.

### Procedimento

```powershell
python -m robot --outputdir results/network_mocking tests/network/network_mocking.robot
$LASTEXITCODE
```

Espera-se um teste aprovado, assertions e teardown aprovados e código `0`. Para comprovar o mecanismo de interceptação, procure no `playwright-log.txt` o evento de execução da regra para `QUERY` e o endpoint da busca; registrar uma regra sem aplicá-la não é evidência suficiente.

### Evidências disponíveis

Na referência final, o cenário registrou `PASS`, status `200`, total e tamanho de `data` iguais a zero, texto esperado e nenhum produto renderizado. O teardown passou.

A linha 91 de `results/refactor_stage_6/playwright-log.txt` registra:

```text
Route rule 0d31cb70-3383-4a62-93ef-f717826759c5 ran for QUERY https://api.practicesoftwaretesting.com/products/search
```

O identificador e a linha pertencem à execução registrada e variam em novas execuções. O evento comprova a aplicação efetiva da regra. O resultado funcional está no XML e no log HTML da mesma execução.

### Limitações

- Valida a reação do frontend à fixture, não a execução real da busca pelo backend.
- O carregamento inicial e demais requisições continuam externos; o cenário não é totalmente isolado ou offline.
- Cobre somente coleção vazia e uma ocorrência interceptada na Page atual.
- Não cobre erros HTTP, falhas de conexão, latência, recuperação, paginação ou múltiplas buscas.
- Regras de rota não interceptam requisições respondidas por service worker; não foi adicionado bloqueio de service workers neste cenário.

## Fault Injection — remoção de produtos após HTTP 500

**Implementação:** [network_resilience.robot](../tests/network/network_resilience.robot). **Tags:** `network`, `mocking`, `resilience`, `external`.

### Objetivo e precondições

Verificar que os produtos anteriormente exibidos são removidos após uma resposta HTTP 500 simulada à busca por `hammer`. Requer o carregamento real da aplicação e pelo menos um produto inicialmente visível. Não comprova comunicação adequada do erro ou Error Recovery.

### Comportamento e dados

A [fixture internal_server_error.json](../fixtures/internal_server_error.json) contém `message` igual a `Simulated internal server error`. O mock é configurado com `status=500`, `times=1` e `on=Page`, retornando o ID da regra. O matcher de interceptação utiliza a URL; o de observação exige endpoint, método `QUERY` e payload JSON com `q=hammer`.

A sequência permanece: aguardar produtos e preencher o termo → configurar mock → registrar promise → clicar → aguardar a resposta → validar status e quantidade renderizada. O teardown fecha o Browser e os recursos associados. O corpo de erro não é tratado como coleção com `total` ou `data`.

### Procedimento e resultado esperado

```powershell
python -m robot --outputdir results/network_resilience tests/network/network_resilience.robot
$LASTEXITCODE
```

Espera-se status HTTP `500`, zero elementos de produto renderizados, teste e teardown aprovados e código `0`. Esse resultado significa aprovação do comportamento verificado sob falha simulada, não aprovação da experiência completa de tratamento do erro.

### Evidências da revisão

- Execução individual: 1 aprovado, saída `0`; setup e teardown aprovados.
- Execução conjunta atual: 4 aprovados, saída `0`; setups e teardowns aprovados.
- `results/http500_review/individual/playwright-log.txt`, linhas 29 e 30: regra aplicada à requisição `QUERY` e captura de status `500`.
- `results/http500_review/combined/playwright-log.txt`, linhas 156 e 157: as mesmas evidências na execução conjunta.

Os números das linhas pertencem aos artefatos dessa revisão e podem mudar em novas execuções.

### Observação exploratória e limites

Durante a investigação visual, a página apresentou `Searched for: hammer`, `0 products found for 'hammer'` e `There are no products found.`, sem mensagem específica de erro identificada. Essa observação foi corroborada por captura da página e leitura exploratória do DOM, registradas em `results/http500_observe`. Não integra as assertions oficiais.

O cenário oficial verifica somente status 500 e remoção dos produtos anteriores. Não verifica título, contador, mensagem de erro, controles habilitados, nova busca, restabelecimento do serviço ou recuperação. O possível problema de comunicação está registrado em [RNL-001](findings.md#rnl-001), sujeito aos requisitos do produto. Latência e falhas de conexão também permanecem planejadas.

## Limites comuns e referências

Windows com PowerShell e Chromium são o ambiente validado. Não há evidência operacional em Linux ou outros navegadores. A ocorrência interna após fechamento do Browser e a ausência de impacto funcional observado estão documentadas no [setup](setup.md).

As assinaturas utilizadas foram verificadas no Libdoc da Browser 21.1.1 instalada. Consulte, por exemplo:

```powershell
python -m robot.libdoc Browser show "Wait For Response"
python -m robot.libdoc Browser show "Mock Responses"
```

Fontes oficiais: [Browser 21.1.1](https://pypi.org/project/robotframework-browser/21.1.1/) e [implementação de rede da versão](https://github.com/MarketSquare/robotframework-browser/blob/v21.1.1/Browser/keywords/network.py).
