![Work In Progress](assets/wip.webp)

# Robot Network Lab

**Laboratório de engenharia de qualidade com Robot Framework e Playwright, focado em interceptação de rede, HTTP mocking, validação da integração entre API e interface e testes de resiliência de aplicações web.**

[![Python 3.12](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Robot Framework 7.5.1](https://img.shields.io/badge/Robot_Framework-7.5.1-00C0B5?logo=robotframework&logoColor=white)](https://robotframework.org/)
[![Browser 21.1.1](https://img.shields.io/badge/Browser-21.1.1-2EAD33)](https://pypi.org/project/robotframework-browser/21.1.1/)
[![Node.js 22](https://img.shields.io/badge/Node.js-22-5FA04E?logo=nodedotjs&logoColor=white)](https://nodejs.org/)
![Quality Engineering](https://img.shields.io/badge/Quality-Engineering-6F42C1)

## Sobre o projeto

Robot Network Lab é um laboratório autoral de engenharia de qualidade dedicado à análise da comunicação entre frontend e API em aplicações web.

O status HTTP 200 indica que a requisição foi bem-sucedida segundo a resposta recebida. A integridade dos dados e sua apresentação na interface exigem verificações adicionais.

O projeto utiliza a aplicação [Toolshop](https://practicesoftwaretesting.com/) como sistema sob teste e combina observação de requisições reais, respostas HTTP simuladas e assertions de interface. A sincronização orientada a eventos permite correlacionar a ação do usuário à resposta correspondente.

### Diferenciais técnicos

- **Network observation:** identificação de respostas por URL, método HTTP `QUERY` e payload da requisição.
- **HTTP mocking:** controle da resposta de um endpoint por meio de fixtures JSON e regras de interceptação com escopo e duração definidos.
- **Fault Injection HTTP 500:** resposta de erro controlada e verificação da remoção dos produtos anteriores, sem pressupor comunicação adequada do erro ou recuperação.
- **Sincronização assíncrona:** registro da espera antes da ação que dispara a requisição, utilizando promises.
- **Consistência API/UI:** validação do total de resultados e da quantidade de produtos efetivamente renderizados na página.
- **Arquitetura modular:** separação entre Page Object, operações de rede, Step Keywords e cenários BDD.

## Experimentos e estratégia de testes

| Suíte | Condição de execução | Verificações |
| :--- | :--- | :--- |
| Browser Smoke | Ambiente de automação isolado da aplicação | Inicialização do Chromium, criação de contexto e página, URL `about:blank`. |
| Network Baseline | API real | Status HTTP, correspondência da requisição e consistência entre dados da resposta e interface. |
| Network Mocking | Resposta simulada, baseada em fixture | Status HTTP 200, coleção vazia, total igual a zero e ausência de produtos renderizados. |
| Network Resilience | Falha HTTP 500 simulada | Captura do status 500 e remoção dos produtos anteriores. Não verifica comunicação do erro nem recuperação. |

O experimento de mocking utiliza o termo `hammer` e fornece uma resposta vazia à interface, permitindo exercitar o estado sem resultados sob uma condição controlada.

**Referência atual:** 4 testes aprovados, 0 falhas, código de saída `0` e setups e teardowns aprovados em `results/http500_review/combined`. A referência histórica ao final da refatoração permanece em `results/refactor_stage_6`, com 3 testes aprovados.

A aplicação efetiva da regra de interceptação também foi confirmada no log da Browser. A estratégia, os procedimentos e os limites dessas evidências estão documentados em [Estratégia de testes](docs/test-strategy.md) e [Experimentos](docs/experiments.md).

## Arquitetura

A solução utiliza arquivos de recurso do Robot Framework para modularizar responsabilidades, mantendo configurações compartilhadas, dados de teste separados e retornos explícitos entre keywords.

![Fluxograma da arquitetura do Robot Network Lab](assets/fluxo1.png)

| Camada | Responsabilidade |
| :--- | :--- |
| Test Scenarios | Precondições, ações e expectativas de cada teste. |
| Step Keywords | Orquestração dos comportamentos expressos em BDD. |
| Page Objects | Encapsulamento de seletores e operações de interface. |
| Network Layer | Matchers HTTP, sincronização, interceptação e validação de respostas. |
| Browser Lifecycle | Inicialização, isolamento e encerramento dos recursos do navegador. |

[Conheça a arquitetura completa e o fluxo de interceptação](docs/architecture.md).

<details>
<summary>Estrutura do repositório</summary>

```text
robot-network-lab/
├── assets/
│   ├── wip.webp
│   └── fluxo1.png
├── config/
│   └── settings.resource
├── docs/
│   ├── architecture.md
│   ├── experiments.md
│   ├── findings.md
│   ├── setup.md
│   └── test-strategy.md
├── fixtures/
│   ├── empty_search.json
│   └── internal_server_error.json
├── resources/
│   ├── common/browser.resource
│   ├── network/search_network.resource
│   ├── pages/search_page.resource
│   └── steps/search_steps.resource
├── tests/
│   ├── network/
│   │   ├── network_baseline.robot
│   │   ├── network_mocking.robot
│   │   └── network_resilience.robot
│   └── smoke/browser_smoke.robot
├── sandbox/                  # probes locais, ignorados pelo Git
├── results/                  # artefatos locais, ignorados pelo Git
├── requirements.txt
└── README.md
```

</details>

## Stack tecnológica

| Tecnologia | Versão de referência | Aplicação |
| :--- | :--- | :--- |
| Python | 3.12 | Ambiente de execução e suporte à automação |
| Robot Framework | 7.5.1 | Suítes, keywords, assertions e BDD |
| Browser Library (Playwright) | 21.1.1 | Automação web e interceptação HTTP |
| Node.js e npm | Node.js 22 | Runtime da camada Playwright |
| Chromium | Gerenciado pela Browser | Navegador de execução |

## Executar localmente

**Ambiente validado:** Windows, PowerShell e Chromium.

Com Python 3.12 e Node.js 22 instalados, execute os comandos a partir da raiz do repositório:

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m Browser.entry init chromium
python -m robot --outputdir results/all tests
```

### Seleção por tags

| Tag | Escopo |
| :--- | :--- |
| `smoke` | Diagnóstico do ambiente de automação |
| `integration` | Integração real entre frontend e API |
| `mocking` | Coleção vazia e falha HTTP 500 simuladas |
| `resilience` | Remoção dos produtos anteriores após HTTP 500 |
| `network` | Experimentos com comunicação HTTP |
| `external` | Cenários dependentes da aplicação pública |

Exemplo de execução seletiva em modo headless:

```powershell
python -m robot --include mocking --variable HEADLESS:True --outputdir results/mocking tests
```

Os resultados são gerados localmente em `results/`, incluindo relatório, log detalhado e artefatos da Browser.

Consulte o [guia de configuração e execução](docs/setup.md) para conhecer os pré-requisitos, as opções de CLI, os artefatos e as ocorrências conhecidas.

## Roadmap

- [x] Investigação de requisições HTTP e Network Baseline
- [x] Interceptação de rede e mocking com fixtures
- [x] Arquitetura modular com BDD nativo
- [x] Fault Injection com HTTP 500 e verificação da remoção dos produtos anteriores
- [ ] Error Recovery, latência e falhas de conexão
- [ ] Ambiente de aplicação controlado com Docker
- [ ] Integração contínua e avaliação de execução paralela

**Escopo atual:** uma página de busca, com dependência da aplicação pública nos testes de rede. O mocking controla a resposta do endpoint interceptado; os demais recursos continuam externos. A execução em Linux permanece pendente de validação.

## Documentação técnica

| Documento | Conteúdo |
| :--- | :--- |
| [Configuração e execução](docs/setup.md) | Pré-requisitos, instalação, parâmetros, comandos e diagnóstico. |
| [Arquitetura](docs/architecture.md) | Camadas, dependências, escopos e sequência de interceptação. |
| [Estratégia de testes](docs/test-strategy.md) | Cobertura, classificação, dados, isolamento e critérios de aprovação. |
| [Experimentos](docs/experiments.md) | Condições, procedimentos, verificações, evidências e limitações. |
| [Potenciais defeitos](docs/findings.md) | Achados, evidências, limitações e recomendações, incluindo RNL-001. |
