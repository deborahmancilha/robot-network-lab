# Configuração e execução

Guia para Windows com PowerShell, ambiente efetivamente validado. Execute os comandos na raiz do repositório clonado. Os imports são relativos, mas a execução operacional em Linux não foi verificada.

## Pré-requisitos e versões

- Python 3.12 com pip e launcher `py`.
- Node.js 22 e npm no `PATH`.
- Acesso à internet para pacotes, componentes da Browser, Chromium e aplicação pública.

A instalação é tradicional, com Node.js do sistema, sem BrowserBatteries. O [requirements.txt](../requirements.txt) é a fonte principal das dependências Python. Versões diretas estão fixadas; as transitivas não possuem lock integral.

| Componente | Versão adotada | Requisito declarado |
| --- | --- | --- |
| Python | 3.12 | Atende às duas bibliotecas. |
| Node.js | 22 | Linha suportada pela Browser selecionada. |
| Robot Framework | 7.5.1 | Python `>=3.8`. |
| Browser | 21.1.1 | Python `>=3.11`; Robot Framework `>=7.1.1,<9.0.0`. |

Ambiente de referência: Windows, PowerShell 7.6.9, Python 3.12.10, Node.js 22.20.0, npm 11.13.0 e pip 26.3.1. A versão do pip não é fixada pelo projeto. Compatibilidade declarada não substitui a execução dos cenários.

## Configuração inicial

### 1. Conferir ferramentas e diretório

```powershell
Test-Path .\requirements.txt
py -3.12 --version
node --version
npm --version
```

Resultados esperados: `True`, Python `3.12.x`, Node.js `v22.x.x` e uma versão do npm.

### 2. Criar e ativar a .venv

Crie o ambiente somente quando ainda não existir:

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
```

### 3. Verificar o interpretador antes da instalação

```powershell
python --version
python -c "import sys; print(sys.executable)"
python -m pip --version
pip --version
```

O Python deve ser `3.12.x`, com executável em `.venv\Scripts\python.exe`. Os dois comandos de pip devem apontar para `.venv\Lib\site-packages\pip`. Os caminhos completos exibidos variam conforme o clone.

### 4. Instalar dependências e preparar Chromium

```powershell
python -m pip install -r requirements.txt
python -m Browser.entry init chromium
```

O segundo comando prepara os componentes Node.js da Browser e o Chromium gerenciado pelo Playwright. Uma instalação comum do Chrome ou Chromium não substitui essa preparação. Resultado esperado: conclusão sem erros.

## Validação do ambiente

```powershell
python -c "import sys; print('prefix:', sys.prefix); print('base_prefix:', sys.base_prefix); print('Ambiente virtual ativo:', sys.prefix != sys.base_prefix)"
python -m pip show robotframework robotframework-browser
python -m pip check
python -m robot --outputdir results/smoke tests/smoke/browser_smoke.robot
$LASTEXITCODE
```

Resultados esperados:

- `sys.prefix` aponta para `.venv`, `sys.base_prefix` para a instalação Python de origem e a comparação retorna `True`.
- As versões correspondem a `requirements.txt`, instaladas dentro da `.venv`.
- `pip check` retorna `No broken requirements found.`
- O smoke passa e o código de saída é `0`.

`pip check` verifica requisitos declarados dos pacotes Python; não valida componentes Node.js nem abertura do navegador. O smoke verifica Browser, Context, Page, URL `about:blank` e teardown. Isolamento de ambiente virtual não é isolamento do sistema operacional.

## Execução das suítes

```powershell
python -m robot --outputdir results/all tests
python -m robot --outputdir results/smoke tests/smoke/browser_smoke.robot
python -m robot --outputdir results/network_baseline tests/network/network_baseline.robot
python -m robot --outputdir results/network_mocking tests/network/network_mocking.robot
python -m robot --outputdir results/network_resilience tests/network/network_resilience.robot
```

Consulte `$LASTEXITCODE` imediatamente após a execução pretendida. O resultado esperado é `0`, com todos os testes selecionados aprovados. O valor pertence ao último comando nativo e não é recuperável retroativamente pelo XML.

### Seleção por tags

| Tag | Cenários esperados |
| --- | --- |
| `smoke` | Browser Smoke. |
| `integration` | Network Baseline. |
| `mocking` | Network Mocking e Network Resilience. |
| `resilience` | Somente Network Resilience (HTTP 500 e remoção de produtos). |
| `network` | Baseline, Mocking e Resilience. |
| `external` | Baseline, Mocking e Resilience. |

```powershell
python -m robot --include smoke --outputdir results/tags/smoke tests
python -m robot --include integration --outputdir results/tags/integration tests
python -m robot --include mocking --outputdir results/tags/mocking tests
python -m robot --include network --outputdir results/tags/network tests
python -m robot --include resilience --outputdir results/tags/resilience tests
```

O smoke não acessa a aplicação pública. Os três cenários de rede dependem dela, mesmo com mocking parcial. A responsabilidade das suítes está na [estratégia de testes](test-strategy.md).

### Configuração pela CLI

Os padrões de [settings.resource](../config/settings.resource) são:

| Variável | Padrão | Uso |
| --- | --- | --- |
| `BASE_URL` | `https://practicesoftwaretesting.com/` | Página inicial dos testes de rede. |
| `API_BASE_URL` | `https://api.practicesoftwaretesting.com` | Base do endpoint observado e interceptado. |
| `BROWSER` | `chromium` | Tipo de navegador; somente Chromium foi validado. |
| `HEADLESS` | `${False}` | Modo visível. |

Valores fornecidos por `--variable` têm precedência sobre os arquivos:

```powershell
python -m robot --variable HEADLESS:True --variable BROWSER:chromium --outputdir results/headless tests
python -m robot --variable API_BASE_URL:https://api.practicesoftwaretesting.com/ --outputdir results/api_config tests
```

A camada de rede remove barras finais da base e acrescenta `/products/search`. Alterar `API_BASE_URL` modifica a expectativa e a regra de mock; não reconfigura o frontend. Ao alterar `BASE_URL`, a API esperada deve continuar alinhada com a aplicação utilizada. A base da API não deve conter query string ou fragmento.

## Artefatos e evidências

| Arquivo | Finalidade |
| --- | --- |
| `output.xml` | Resultado estruturado, status, argumentos e mensagens. |
| `log.html` | Execução detalhada; permite expandir steps até keywords nativas. |
| `report.html` | Resumo dos resultados. |
| `playwright-log.txt` | Eventos internos da Browser e aplicação das regras de interceptação. |

Todos ficam sob o `--outputdir` escolhido. O `.gitignore` exclui `results/`, `.venv/`, caches e logs de execução; arquivos já versionados não são removidos por regras de ignore. Nova execução no mesmo destino pode substituir artefatos. Os registros locais não acompanham o clone.

A referência histórica final da refatoração está em `results/refactor_stage_6`, com três testes aprovados e código `0`. Os resultados e limites são descritos nos [experimentos](experiments.md). A seleção por tags e as execuções individuais foram verificadas na etapa anterior em `results/refactor_stage_5`. Não é necessário executar novamente toda essa matriz para usar o projeto.

A referência atual de quatro testes aprovados está em `results/http500_review/combined`, com código `0` e todos os setups e teardowns aprovados. O HTTP 500 passou também individualmente em `results/http500_review/individual`. A interceptação `QUERY` e a captura do status `500` foram confirmadas nos logs. A tag `resilience` foi conferida na implementação; não houve nova execução seletiva por tags nesta atualização documental.

`results/` é reservado a artefatos. Probes exploratórios ficam em `sandbox/`, também ignorado pelo Git; os cenários oficiais ficam em `tests/`. Evidências locais da observação visual em `results/http500_observe` estão relacionadas ao [RNL-001](findings.md#rnl-001).

## Rotina por sessão

Na raiz do repositório, ative a `.venv` em cada novo PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

Não recrie o ambiente ou reinstale os componentes a cada sessão. Para desativar:

```powershell
deactivate
```

A desativação restaura a resolução anterior dos comandos, sem excluir a `.venv`. A ativação, desativação e reativação em processo independente foram verificadas no ambiente de referência.

## Solução de problemas e limites conhecidos

| Sintoma | Verificação |
| --- | --- |
| Arquivo de requisitos não encontrado | Execute `Test-Path .\requirements.txt` e confirme a raiz do clone. |
| Python 3.12 indisponível | Consulte `py -0p` antes de criar a `.venv`. |
| Python ou pip fora da `.venv` | Ative o ambiente e repita a identificação do interpretador. |
| `Activate.ps1` bloqueado | Consulte a documentação oficial de `venv` e a política do ambiente; essa falha e sua correção não foram reproduzidas no projeto. |
| Inicialização ou teste falha | Preserve a saída e os artefatos; confira ferramentas e disponibilidade externa antes de alterar timeouts. |

### Mensagem interna após fechamento do Browser

Na Browser 21.1.1, foi observada `No Browser is open but needed for this operation`, com stack em `setTimeout`, depois de `closeBrowser` concluir com sucesso. Na investigação, ocorreram duas mensagens por suíte em execuções individuais e conjuntas de smoke, baseline e mocking. Consultas posteriores a `getBrowserCatalog` passaram; testes e teardowns foram aprovados e a seção de erros do XML permaneceu vazia.

O código oficial mostra a restauração de configurações nos encerramentos de escopo: [listeners e registro do timeout](https://github.com/MarketSquare/robotframework-browser/blob/v21.1.1/Browser/browser.py), [SettingsStack.end](https://github.com/MarketSquare/robotframework-browser/blob/v21.1.1/Browser/utils/settings_stack.py) e [set_playwright_timeout](https://github.com/MarketSquare/robotframework-browser/blob/v21.1.1/Browser/keywords/browser_control.py). A camada Python trata a ausência de Browser nessa operação, mas o evento interno Node.js já registrado permanece. A correspondência das duas mensagens com o fim de teste e suíte é sustentada pelo código, sem instrumentação direta dos callbacks. O `setTimeout` da stack configura timeout; não demonstra timeout de uma busca.

Não houve impacto funcional observado. O comportamento não foi classificado como bug oficialmente reconhecido. Teardown, timeouts e nível de log foram preservados. Registros da investigação estão em `results/lifecycle_review`, quando disponíveis localmente. Com a hierarquia atual, a quantidade de callbacks pode diferir; a contagem histórica não é critério de aprovação.

## Referências oficiais

- [Python 3.12: venv](https://docs.python.org/3.12/library/venv.html).
- [Robot Framework 7.5.1](https://pypi.org/project/robotframework/7.5.1/).
- [Browser 21.1.1](https://pypi.org/project/robotframework-browser/21.1.1/).
- [Metadados da Browser 21.1.1](https://pypi.org/pypi/robotframework-browser/21.1.1/json).
- [pip: arquivos de requisitos](https://pip.pypa.io/en/stable/user_guide/#requirements-files).
- [pip check](https://pip.pypa.io/en/stable/cli/pip_check/).

As keywords da versão instalada podem ser consultadas sem gerar arquivos:

```powershell
python -m robot.libdoc Browser list
python -m robot.libdoc Browser show "Wait For Response"
```
