# Arquitetura

## Visão geral

O Robot Network Lab separa intenção do cenário, composição de comportamentos, operações de interface e operações de rede. A implementação usa arquivos `.resource` e keywords nativas, sem bibliotecas Python customizadas. A cobertura atual possui quatro cenários: smoke, baseline, coleção vazia simulada e Fault Injection HTTP 500 com remoção dos produtos anteriores.

```mermaid
flowchart TD
    Suites[Suítes de rede] --> Common[common/browser.resource]
    Suites --> Steps[steps/search_steps.resource]
    Suites --> Network[network/search_network.resource]
    Steps --> Page[pages/search_page.resource]
    Steps --> Network
    Common --> Config[config/settings.resource]
    Network --> Config
    Common --> Browser[Browser Library]
    Page --> Browser
    Network --> Browser
    Smoke[smoke/browser_smoke.robot] --> Common
    Smoke --> Browser
    Fixtures[fixtures/empty_search.json] -. caminho fornecido pelo cenário .-> Network
```

As setas representam imports ou uso de keywords. A fixture é um dado fornecido ao mock, não um resource importado. As suítes também acessam keywords da Network Layer disponibilizadas transitivamente pelo resource de steps; nem toda operação exige um wrapper de step.

## Responsabilidades

| Componente | Responsabilidade | Limite |
| --- | --- | --- |
| [Configurações](../config/settings.resource) | Padrões de URL, navegador e headless. | Não executa ações. |
| [Ciclo de vida](../resources/common/browser.resource) | Criar Browser, Context e Page; fechar recursos. | Não conhece busca, API ou fixture. |
| [Page Object](../resources/pages/search_page.resource) | Seletores `data-test`, ações e assertions da página. | Não conhece o payload nem a resposta HTTP. |
| [Network Layer](../resources/network/search_network.resource) | Endpoint, matcher, promise, captura, mock, status e extração das quantidades. | Não conhece seletores nem aciona a interface. |
| [Step Keywords](../resources/steps/search_steps.resource) | Compor operações para os comportamentos de busca. | Não duplica seletores nem implementação HTTP. |
| [Cenários](../tests) | Precondições, termo pesquisado e expectativas específicas. | Não implementam manipulação do DOM ou construção do matcher. |

## Page Object Model

`search_page.resource` centraliza os seletores `search-query`, `search-submit`, `search-caption`, `search-result-count` e `product-name`. Preenchimento e submissão são operações separadas para permitir configurar interceptação e observação antes do clique.

A verificação do título separa localização e conteúdo: aguarda visibilidade e usa `Get Text` com igualdade. As demais verificações recebem o texto e a quantidade esperados como argumentos. O Page Object não decide se o total deve vir da API real ou de um valor fixo.

## Network Abstraction Layer

`Obter endpoint da busca` usa `API_BASE_URL.rstrip('/') + '/products/search'`. A base deve representar o endereço da API sem query string ou fragmento. A configuração altera o endereço esperado pelo teste, não o endereço utilizado pelo frontend.

O matcher de observação é uma arrow function sobre Response que exige URL exata, método `QUERY` e `postDataJSON()?.q` igual ao termo recebido. URL, método e termo são serializados com `json.dumps`, utilizando referências `$variable` no `Evaluate`. Isso evita inserir dados sem escape em expressões Python ou JavaScript. O operador `?.` não captura erros de parsing de um corpo inválido.

O matcher do mock é a URL construída, interpretada pelo mecanismo de rotas da Browser; não é a arrow function de observação. A interceptação atual não filtra método ou payload, embora a resposta observada seja identificada por esses critérios. O status é validado depois da captura, evitando transformar uma resposta HTTP de erro em simples timeout por filtragem do status.

`Obter quantidades da resposta de busca` retorna dois valores: `response.body[total]` e o tamanho de `response.body[data]`. Total da busca e quantidade da página não são intercambiáveis.

## BDD, composição e escopos

As suítes de rede e o resource de steps declaram `Language: pt-BR`. Os prefixos nativos expressam precondições, ações e expectativas sem plugin BDD adicional. O smoke permanece procedural.

O primeiro step aguarda os produtos e preenche o termo. O step de execução registra a promise, submete a busca pelo Page Object e aguarda a resposta, retornando-a ao cenário. Os steps de resultado compõem as verificações mantendo as expectativas explícitas nos argumentos. Steps comportamentais de status e configuração do mock delegam às keywords da camada de rede, preservando argumentos e retornos explícitos.

Os imports são relativos ao arquivo que os declara. Argumentos e retornos transportam promise, resposta e quantidades; as variáveis de execução são locais a cenários ou keywords. Não há `Set Global Variable` nem estado mutável compartilhado entre testes. Os cenários de mocking e HTTP 500 recebem o ID da regra, mas não o utilizam para remoção manual no fluxo atual.

Os padrões de `settings.resource` podem ser sobrescritos com `--variable`, cuja precedência é maior que a dos arquivos. O método `QUERY` permanece específico da camada de busca. A fixture pertence ao cenário e usa caminho baseado em `${CURDIR}`.

## Ciclo de vida e isolamento

O Test Setup cria um Browser, um Context e uma Page novos por teste. O smoke abre `about:blank`; os testes de rede abrem `BASE_URL`. O Test Teardown chama `Close Browser`, encerrando também contexts e pages associados. O teardown é executado mesmo após falha de setup ou teste; se não houver Browser aberto, seu próprio fechamento poderá falhar. Não há garantia de sucesso em toda falha de infraestrutura.

O mock usa `times=1` e `on=Page`. Sua regra termina pelo consumo, fechamento da Page/Context ou remoção explícita suportada pela Browser. O cenário atual depende do consumo e do fechamento, sem adicionar remoção redundante. A duração da regra não deve ser confundida com o escopo de uma variável Robot ou com o encerramento automático de um teste.

O isolamento dos recursos do navegador não torna o cenário de mocking independente da aplicação pública: carregamento inicial e demais requisições continuam reais.

O Fault Injection HTTP 500 reutiliza o mesmo mecanismo de interceptação, com `internal_server_error.json` e status `500`. O step comportamental retorna o ID da regra sem duplicar a implementação de rede. Após a captura, o cenário valida status 500 e zero produtos renderizados; não lê `total` ou `data` da fixture de erro nem verifica mensagens ou recuperação. O step de quantidade delega a assertion ao Page Object.

## Fluxo da busca com mocking

```mermaid
sequenceDiagram
    participant T as Cenário
    participant S as Steps
    participant P as Page Object
    participant N as Network Layer
    participant B as Browser / Playwright
    participant A as Aplicação pública
    T->>B: Setup via resource comum: Browser, Context, Page
    B->>A: Carregar aplicação e produtos reais
    T->>S: Produtos disponíveis para buscar hammer
    S->>P: Aguardar produtos e preencher hammer
    T->>N: Configurar mock com fixture, 200, times=1, Page
    N->>B: Mock Responses com matcher de URL
    B-->>T: ID da regra, retornado pela Network Layer
    T->>S: Realizar busca e capturar resposta
    S->>N: Registrar espera para hammer
    N->>B: Promise To: Wait For Response
    N-->>S: Promise
    S->>P: Submeter busca
    P->>B: Click
    B->>B: Interceptar QUERY e responder com fixture
    S->>N: Aguardar resposta com promise
    N->>B: Wait For
    N-->>S: Resposta capturada
    S-->>T: Resposta
    T->>N: Validar status 200
    T->>S: Validar total 0 e tamanho de data 0
    S->>N: Extrair total e quantidade da página
    T->>S: Validar título, texto e zero produtos
    S->>P: Assertions da interface
    T->>B: Teardown via resource comum: Close Browser
```

O diagrama representa a coleção vazia com status 200. O cenário HTTP 500 mantém a mesma ordem de registro, clique e espera, substitui a fixture/status e verifica somente status e remoção de produtos.

O clique não ocorre antes do registro da espera. Receber a resposta não garante renderização concluída: as verificações da interface são executadas separadamente, sem pausas fixas. O log permite expandir os steps até as keywords nativas.

## Decisões e limites

- Resources mantêm a solução próxima do Robot Framework e evitam dependências adicionais.
- A separação entre preenchimento e clique preserva o controle temporal dos experimentos de rede.
- Uma resposta local explícita evita acoplamento entre steps por estado global.
- As expectativas dinâmicas do baseline e as fixas do mocking permanecem distintas.
- Fault Injection HTTP 500 está implementado e validado. Error Recovery, latência e falhas de conexão permanecem planejados. Não existem abstração genérica de API ou execução paralela, e Linux não foi validado.
- A organização permite novas operações de rede, mas sua implementação exige experimentos próprios.

A ocorrência interna após o fechamento do Browser, seus limites e fontes oficiais estão no [setup](setup.md). Cobertura e critérios de aprovação estão na [estratégia](test-strategy.md).

O potencial defeito de comunicação do erro está registrado em [RNL-001](findings.md#rnl-001). A sua observação exploratória não amplia as assertions do cenário oficial.
