# Experimentos técnicos

Este documento registra o escopo, as estratégias e as evidências dos experimentos implementados no Robot Network Lab. A preparação do ambiente está descrita no [guia de setup](setup.md).

## CT01 — Network Baseline na busca de produtos

### Objetivo e escopo

Validar a comunicação HTTP de uma busca por `hammer` na Toolshop e a consistência entre a resposta da API e a interface. O cenário está implementado em [tests/network/network_baseline.robot](../tests/network/network_baseline.robot).

O fluxo abre o Chromium em modo visível, cria um Context e uma Page, acessa `https://practicesoftwaretesting.com/`, aguarda o primeiro produto ficar visível, preenche o campo de busca e aciona o botão de pesquisa. O Test Teardown executa `Close Browser`, encerrando também os contexts e pages associados.

### Contrato observado e identificação da resposta

| Critério | Valor esperado |
| --- | --- |
| Endpoint | `https://api.practicesoftwaretesting.com/products/search` |
| Método HTTP | `QUERY` |
| Campo do payload JSON | `q` igual a `hammer` |
| Status da resposta | `200`, verificado em assertion separada |

`QUERY` é o método identificado na requisição da aplicação. O termo de busca é verificado no corpo JSON da requisição, não em parâmetros da URL.

O matcher utilizado por `Wait For Response` é uma arrow function JavaScript que recebe um objeto Response do Playwright:

```javascript
response => response.url() === 'https://api.practicesoftwaretesting.com/products/search' && response.request().method() === 'QUERY' && response.request().postDataJSON()?.q === 'hammer'
```

Os três critérios são combinados com `&&`: a resposta precisa corresponder à URL exata, ao método e ao termo pesquisado. O operador `?.` permite verificar `q` quando o corpo interpretado estiver disponível; ele não trata erros de parsing de um corpo inválido. O matcher não filtra pelo status, permitindo que uma resposta de erro correspondente seja capturada e reprovada pela assertion HTTP.

### Estratégia de sincronização

1. `Promise To` inicia `Wait For Response` em segundo plano, com o matcher e timeout de `15s`, antes da ação que dispara a busca.
2. `Click` aciona o botão de pesquisa.
3. `Wait For` aguarda a promise e atribui a resposta capturada a `${response}`.
4. As verificações da interface aguardam o título visível e validam seu conteúdo, o total e a quantidade de elementos renderizados.

Essa ordem evita iniciar a espera somente depois do clique, quando a resposta já poderia ter ocorrido. O recebimento da resposta HTTP e a atualização da interface são verificados separadamente, sem pausas fixas.

O título é localizado por `css=[data-test="search-caption"]`. Sua localização é separada da assertion textual:

```robotframework
Wait For Elements State    ${SEARCH_RESULT_TITLE}    visible
Get Text    ${SEARCH_RESULT_TITLE}    ==    Searched for: hammer
```

### Assertions

| Verificação | Fonte do valor esperado | Critério |
| --- | --- | --- |
| Status HTTP | Contrato esperado do cenário | `${response.status}` igual a `200`. |
| Termo apresentado no título | Entrada da busca | Título igual a `Searched for: hammer`. |
| Total informado na interface | `${response.body}[total]` | Texto igual a `${api_total} products found for 'hammer'`. |
| Quantidade renderizada | Tamanho de `${response.body}[data]` | Contagem de `css=[data-test="product-name"]` igual a `${page_count}`. |

O total da busca e a quantidade da página são conceitos distintos. O cenário não exige que sejam iguais: o primeiro vem de `total`; o segundo é calculado com `Get Length` sobre `data`. A contagem usa a keyword nativa `Get Element Count` com assertion integrada.

### Reprodução

Com o ambiente configurado, execute na raiz do repositório, no PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
python -m robot --outputdir results/network_baseline tests/network/network_baseline.robot
$LASTEXITCODE
```

Resultado esperado: um teste aprovado, nenhum reprovado e código de saída `0`. Consulte `results/network_baseline/log.html` para os detalhes e `results/network_baseline/report.html` para o resumo. O registro estruturado fica em `results/network_baseline/output.xml`; o diretório `results/` é ignorado pelo Git. Novas execuções no mesmo diretório substituem os artefatos anteriores.

### Resultado validado

| Evidência | Resultado obtido |
| --- | --- |
| Data da execução | 29/12/2026, conforme `output.xml`. |
| Resultado | `PASS`: 1 teste aprovado, 0 reprovados e 0 ignorados. |
| Código de saída | `0`, capturado imediatamente após a execução. |
| Status HTTP | `200`. |
| Total retornado pela API | 6. |
| Itens na página da resposta | 6. |
| Texto da interface | `6 products found for 'hammer'`. |
| Quantidade de produtos renderizados | 6, confirmada pela assertion. |
| Test Teardown | `Close Browser` com status `PASS`. |
| Ambiente | Windows, Python 3.12.10, Robot Framework 7.5.1 e Browser 21.1.1. |

O `log.html` foi aberto no Chromium e o teste expandido foi inspecionado. As assertions de total e quantidade renderizada concluíram com sucesso. Os valores numéricos acima registram essa execução; não são valores fixos exigidos pelo teste.

### Limitações da cobertura

- Valida somente a página de resultados retornada nessa busca; não navega pela paginação nem confere a soma de todas as páginas com `total`.
- Compara quantidades e textos, sem verificar a identidade, a ordem ou os demais atributos de cada produto renderizado.
- Executa uma busca pelo termo `hammer`; não cobre outros termos, ausência de resultados ou caracteres especiais.
- Usa a aplicação e a API públicas reais, sujeitas a indisponibilidade e alterações de dados ou contrato.
- Observa a resposta de rede sem interceptá-la ou modificá-la. Não implementa API mocking, injeção de falhas ou testes de resiliência.
- O fluxo foi validado no Chromium em modo visível no Windows; não estabelece cobertura de outros navegadores ou plataformas.

### Referência das keywords

As assinaturas e os comportamentos utilizados foram consultados no Libdoc da Browser 21.1.1 instalada. Para consultar uma keyword no mesmo ambiente:

```powershell
python -m robot.libdoc Browser show "Wait For Response"
```

Consulte também a [documentação da distribuição Browser 21.1.1](https://pypi.org/project/robotframework-browser/21.1.1/).
