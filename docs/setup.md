# Configuração do ambiente

Este guia descreve a configuração do Robot Network Lab no Windows com PowerShell. Execute os comandos a partir da raiz do repositório clonado, onde está `requirements.txt`.

## Pré-requisitos

- Python 3.12 com pip e launcher `py` disponíveis.
- Node.js 22 e npm disponíveis no `PATH`.
- Acesso à internet para obter pacotes Python, dependências Node.js e Chromium.

O procedimento utiliza a instalação tradicional da Browser com Node.js instalado no sistema, sem BrowserBatteries. Outras plataformas não foram verificadas neste projeto.

## Versões e compatibilidade

O [requirements.txt](../requirements.txt) é a fonte principal das dependências Python e de suas versões. As dependências diretas estão fixadas; as transitivas não estão integralmente fixadas. Portanto, instalações em momentos diferentes podem apresentar diferenças.

| Componente | Versão adotada | Compatibilidade declarada |
| --- | --- | --- |
| Python | 3.12 | Atende aos requisitos das bibliotecas selecionadas. |
| Node.js | 22 | Linha suportada pela instalação tradicional da Browser 21.1.1. |
| Robot Framework | 7.5.1 | Requer Python `>=3.8`. |
| Robot Framework Browser | 21.1.1 | Requer Python `>=3.11` e Robot Framework `>=7.1.1,<9.0.0`. |

### Ambiente de referência e evidências

| Componente | Versão utilizada |
| --- | --- |
| Sistema operacional | Windows |
| PowerShell | 7.6.9 |
| Python | 3.12.10 |
| Node.js | 22.20.0 |
| npm | 11.13.0 |
| pip | 26.3.1 |

Foram verificados a criação da `.venv`, a ativação e a desativação, a ativação em nova sessão independente do PowerShell, a associação do interpretador e do pip e as versões instaladas de Robot Framework e Browser. O comando `pip check` não identificou inconsistências nos requisitos dos pacotes Python instalados.

O smoke test em `tests/smoke/browser_smoke.robot` passou, conforme o registro em `results/smoke/output.xml`: criação do Chromium em modo visível, criação de Context e Page, assertion da URL `about:blank` e fechamento do Browser no Test Teardown. Isso comprova o funcionamento básico da integração entre Browser, Node.js e Chromium no ambiente de referência. Não valida acesso a aplicações externas, tráfego de rede, API mocking ou resiliência.

O Libdoc da Browser 21.1.1 confirmou a disponibilidade de `Wait For Request`, `Wait For Response`, `Mock Responses`, `Modify Responses`, `Abort Requests`, `Set Offline`, `Send API Request`, `Remove Route Rule` e `Remove All Route Rules`. A consulta confirma a presença e as assinaturas das keywords, sem validar seu comportamento em execução.

## Configuração inicial

### 1. Conferir os pré-requisitos

```powershell
Test-Path .\requirements.txt
py -3.12 --version
node --version
npm --version
```

Resultados esperados: `True` para a existência de `requirements.txt`, Python `3.12.x`, Node.js `v22.x.x` e uma versão do npm. A presença dos comandos não valida a integração com a Browser.

### 2. Criar e ativar o ambiente virtual

Quando a `.venv` ainda não existir, crie-a explicitamente com Python 3.12:

```powershell
py -3.12 -m venv .venv
```

Ative o ambiente no terminal atual:

```powershell
.\.venv\Scripts\Activate.ps1
```

A ativação prioriza os executáveis da `.venv` no `PATH`. O prompt normalmente passa a exibir `(.venv)`; confirme o interpretador conforme a seção de validação antes de instalar pacotes.

### 3. Instalar as dependências Python

Com a `.venv` ativada:

```powershell
python -m pip install -r requirements.txt
```

O comando instala as dependências definidas no repositório usando o pip do interpretador ativo. Não é necessário atualizar o pip a cada configuração; sua versão não é fixada pelo projeto.

### 4. Preparar a Browser e o Chromium

```powershell
python -m Browser.entry init chromium
```

O comando prepara as dependências Node.js da Browser e o Chromium gerenciado pelo Playwright. O argumento `chromium` seleciona somente esse navegador. Uma instalação comum do Chrome ou Chromium no sistema não substitui essa preparação.

Resultado esperado: conclusão sem erros da instalação dos componentes solicitados. Confirme o funcionamento do navegador com o smoke test descrito abaixo.

## Validação do ambiente

Execute as verificações com a `.venv` ativada.

### Interpretador e pip

```powershell
python --version
python -c "import sys; print(sys.executable)"
python -m pip --version
pip --version
```

Resultados esperados:

- Python `3.12.x`.
- Executável localizado em `.venv\Scripts\python.exe` dentro do repositório.
- Ambos os comandos do pip apontando para `.venv\Lib\site-packages\pip`, associados ao Python 3.12.

Os comandos exibem caminhos absolutos do ambiente local; a parte anterior a `.venv` varia conforme o diretório do clone.

### Isolamento do ambiente virtual

```powershell
python -c "import sys; print('prefix:', sys.prefix); print('base_prefix:', sys.base_prefix); print('Ambiente virtual ativo:', sys.prefix != sys.base_prefix)"
```

Resultados esperados: `sys.prefix` aponta para `.venv`, `sys.base_prefix` aponta para a instalação Python de origem e `Ambiente virtual ativo` é `True`. Isso confirma o uso de um ambiente virtual; não representa isolamento do sistema operacional.

### Versões e consistência das dependências

```powershell
python -m pip show robotframework robotframework-browser
python -m pip check
```

As versões devem corresponder às definições em `requirements.txt`, e o campo `Location` deve estar dentro da `.venv`. O resultado esperado de `pip check` é:

```text
No broken requirements found.
```

Essa verificação cobre os requisitos declarados dos pacotes Python. Não verifica os componentes Node.js nem a execução do Chromium.

### Smoke test do Chromium

Com a `.venv` ativada, execute:

```powershell
python -m robot --outputdir results/smoke tests/smoke/browser_smoke.robot
```

**Resultado esperado:** um teste aprovado, nenhum reprovado e saída do processo com código `0`. O teste abre o Chromium em modo visível (`headless=${False}`), cria um Context e uma Page, verifica a igualdade da URL com `about:blank` e fecha o Browser pelo Test Teardown. O fechamento inclui os contexts e pages associados.

**Resultado obtido:** execução aprovada, conforme a inspeção de `results/smoke/output.xml`.

| Evidência | Resultado registrado |
| --- | --- |
| Data da execução | 29/12/2026, conforme o XML. |
| Status | `PASS`. |
| Total de testes | 1. |
| Aprovados | 1. |
| Reprovados | 0. |
| Ignorados | 0. |
| Test Teardown | `Close Browser` com status `PASS`. |
| Robot Framework | 7.5.1, conforme o gerador do XML. |
| Browser Library | 21.1.1, confirmada pelo Libdoc da instalação revisada. |
| Código de saída | Não capturado na execução original; não confirmado pela revisão dos artefatos. |

Para conferir o código de saída em futuras execuções, consulte `$LASTEXITCODE` imediatamente após o comando do Robot Framework:

```powershell
$LASTEXITCODE
```

O resultado esperado é `0`. Esse valor pertence ao último comando nativo executado e não pode ser recuperado retroativamente a partir do XML.

Os artefatos confirmados em `results/smoke` são `output.xml`, `log.html`, `report.html` e `playwright-log.txt`. O XML registra os resultados; os arquivos HTML permitem consultar o log detalhado e o relatório da execução.

O `.gitignore` exclui `results/` e `.venv/`. A correspondência das regras foi confirmada com `git check-ignore` para os quatro artefatos do smoke test e para `.venv/Scripts/python.exe`. A consulta com `git ls-files results .venv` não retornou arquivos versionados nesses diretórios. Regras de ignore não removem arquivos que já estejam versionados.

### Consultar as keywords pelo Libdoc

```powershell
python -m robot.libdoc Browser list
```

A saída deve listar as keywords da biblioteca instalada, incluindo as keywords de rede registradas nas evidências deste guia. Para consultar uma assinatura e sua documentação:

```powershell
python -m robot.libdoc Browser show "Mock Responses"
```

## Rotina de desenvolvimento

### Executar suítes e selecionar por tags

Com a `.venv` ativada, execute na raiz do repositório:

```powershell
python -m robot --outputdir results/all tests
python -m robot --outputdir results/smoke tests/smoke/browser_smoke.robot
python -m robot --outputdir results/network_baseline tests/network/network_baseline.robot
python -m robot --outputdir results/network_mocking tests/network/network_mocking.robot
```

As suítes de rede utilizam `Language: pt-BR` e os prefixos BDD nativos; o smoke mantém o estilo procedural. A resposta capturada é retornada ao cenário como variável local. As Step Keywords em `resources/steps/search_steps.resource` compõem Page Object e operações de rede, sem armazenar estado entre steps.

| Seleção | Cenários executados |
| --- | --- |
| `smoke` | Browser Smoke. |
| `integration` | Network Baseline. |
| `mocking` | Network Mocking. |
| `network` | Network Baseline e Network Mocking. |
| `external` | Network Baseline e Network Mocking, ambos dependentes da aplicação pública. |

```powershell
python -m robot --include smoke --outputdir results/tags/smoke tests
python -m robot --include integration --outputdir results/tags/integration tests
python -m robot --include mocking --outputdir results/tags/mocking tests
python -m robot --include network --outputdir results/tags/network tests
```

O smoke abre somente `about:blank`. No mocking, a interceptação cobre apenas a requisição de busca; a classificação `external` permanece necessária. Não há cenários classificados como `resilience`.

### Configurações compartilhadas

Os padrões estão em `config/settings.resource`: `BASE_URL` (aplicação pública), `API_BASE_URL` (API pública), `BROWSER` (`chromium`) e `HEADLESS` (`${False}`, modo visível). Os testes importam `resources/common/browser.resource`, que importa a biblioteca Browser e as configurações por caminhos relativos ao próprio arquivo. As keywords importadas ficam disponíveis nos testes.

O Test Setup cria um Browser, um Context e uma Page por teste. O Test Teardown fecha explicitamente o Browser e seus recursos associados, inclusive após falha do teste ou do setup. O smoke utiliza `about:blank` explicitamente e não depende das URLs externas.

As variáveis declaradas nos resources fornecem padrões para as suítes que os importam. Argumentos como `${url}` são locais à keyword; não há uso de variáveis globais mutáveis. Valores fornecidos por `--variable` têm precedência sobre os padrões dos arquivos:

```powershell
python -m robot --variable HEADLESS:True --variable BROWSER:chromium --outputdir results/headless tests
```

`BASE_URL` e `API_BASE_URL` também podem ser sobrescritas pela CLI. O resource `resources/network/search_network.resource` constrói o endpoint adicionando `/products/search` à base da API, após remover barras finais. Esse endpoint é utilizado tanto na observação quanto no mock. A configuração da API define o endereço esperado pelo teste; não altera o endereço que o frontend utiliza. Ao apontar para outro ambiente, aplicação e API precisam estar alinhadas.

A camada de rede recebe o termo de busca e serializa URL, método `QUERY` e termo com `json.dumps` antes de construir a arrow function de observação. A interceptação utiliza o matcher de URL da Browser, separadamente. Promises, respostas e IDs de regra são retornados explicitamente, sem estado global mutável. O mock existente permanece limitado a uma ocorrência na Page; seu encerramento também é garantido pelo fechamento da Page no teardown. As expectativas de status, total e quantidade permanecem definidas nos cenários.

A extração das configurações e do ciclo de vida foi validada no Windows com os três testes individualmente e em conjunto. A execução conjunta passou nos modos visível e headless, com código de saída `0`, setups e teardowns aprovados e aplicação do mock confirmada pelo log da Browser. Os passos funcionais e seus argumentos foram comparados com `results/refactor_reference/output.xml`, preservando assertions e sincronização. Os novos artefatos estão em `results/refactor_stage_2`; os resultados anteriores foram preservados. Os imports utilizam caminhos relativos, mas a execução em Linux ainda não foi verificada.

### Iniciar uma nova sessão

Abra o PowerShell na raiz do repositório e ative o ambiente:

```powershell
.\.venv\Scripts\Activate.ps1
```

A ativação vale somente para a sessão atual. Não é necessário recriar a `.venv`, reinstalar os pacotes ou inicializar o Chromium a cada abertura do terminal.

### Encerrar a sessão

```powershell
deactivate
```

A desativação restaura a resolução anterior dos comandos e não exclui a `.venv`. Após esse comando, `python` pode apontar para outra instalação ou deixar de estar disponível, conforme o `PATH` anterior.

## Solução de problemas

| Sintoma | Verificação e ação |
| --- | --- |
| `requirements.txt` não encontrado | Confirme a raiz do repositório com `Test-Path .\requirements.txt`. |
| `py -3.12` não encontra o Python | Consulte as instalações com `py -0p` e confirme a disponibilidade do Python 3.12 antes de criar a `.venv`. |
| Python ou pip aponta para fora da `.venv` | Ative o ambiente no terminal atual e repita as verificações de interpretador e pip. |
| `Activate.ps1` bloqueado por política de execução | Consulte a orientação oficial do módulo `venv` e a política aplicável ao ambiente. Essa falha e sua correção não foram reproduzidas neste projeto. |
| Inicialização da Browser ou smoke test termina com erro | Confira as versões de Node.js e npm e preserve a saída do comando e os artefatos de execução para diagnóstico. |

### Mensagem interna após o fechamento do Browser

Na Browser 21.1.1, foi observada a mensagem `No Browser is open but needed for this operation`, com stack em `setTimeout`, após `closeBrowser` concluir com sucesso. Foram registradas duas ocorrências por suíte, tanto na execução conjunta quanto nas execuções individuais de smoke, baseline e mocking. As consultas posteriores a `getBrowserCatalog` concluíram com sucesso, os testes e teardowns passaram, e a seção de erros do XML do Robot permaneceu vazia.

O código da versão mostra a restauração de configurações no encerramento dos escopos de teste e suíte: [listeners e registro do timeout](https://github.com/MarketSquare/robotframework-browser/blob/v21.1.1/Browser/browser.py), [SettingsStack.end](https://github.com/MarketSquare/robotframework-browser/blob/v21.1.1/Browser/utils/settings_stack.py) e [set_playwright_timeout](https://github.com/MarketSquare/robotframework-browser/blob/v21.1.1/Browser/keywords/browser_control.py). A camada Python trata especificamente a ausência de Browser nessa operação; o evento já registrado no componente Node.js permanece no log. A correspondência das duas mensagens com os dois encerramentos de escopo é sustentada pelo código, sem instrumentação direta dos callbacks.

Não foi observado impacto funcional nas execuções verificadas. A ocorrência não foi classificada como bug oficialmente reconhecido e não motivou alteração do teardown, dos timeouts ou do nível de log. Os registros de investigação estão em `results/lifecycle_review`, quando disponíveis localmente; artefatos de execução não são versionados.

## Referências oficiais

- [Python 3.12: criação e uso de ambientes virtuais](https://docs.python.org/3.12/library/venv.html).
- [Robot Framework 7.5.1](https://pypi.org/project/robotframework/7.5.1/).
- [Metadados do Robot Framework 7.5.1](https://pypi.org/pypi/robotframework/7.5.1/json).
- [Browser 21.1.1: instalação com Node.js](https://pypi.org/project/robotframework-browser/21.1.1/).
- [Metadados da Browser 21.1.1](https://pypi.org/pypi/robotframework-browser/21.1.1/json).
- [pip: instalação a partir de arquivos de requisitos](https://pip.pypa.io/en/stable/user_guide/#requirements-files).
- [pip check: verificação de dependências instaladas](https://pip.pypa.io/en/stable/cli/pip_check/).
