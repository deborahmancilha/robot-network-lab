# Potenciais defeitos

Este documento centraliza achados dos experimentos. Uma observação reproduzida não substitui a confirmação dos requisitos do produto. Aprovação de um teste significa atendimento às suas assertions, não ausência de problemas na experiência do usuário.

<a id="rnl-001"></a>

## RNL-001

**Título:** Falha HTTP 500 apresentada como ausência de resultados.

| Campo | Registro |
| --- | --- |
| Técnica de descoberta | Fault Injection. |
| Classificação | Potencial defeito, sujeito à confirmação dos requisitos do produto. |
| Severidade sugerida | Média. |
| Impacto | Possibilidade de interpretação incorreta pelo usuário. |
| Expectativa de qualidade | Distinguir uma falha do serviço de uma operação bem-sucedida sem resultados. |
| Estado | Aberto para confirmação dos requisitos; não classificado como defeito oficialmente reconhecido. |

### Comportamento observado

Após receber uma resposta HTTP 500 simulada na busca por `hammer`, a interface apresenta `Searched for: hammer` e `0 products found for 'hammer'`, sem mensagem específica de erro identificada durante a investigação manual. A área de resultados também mostra `There are no products found.`.

A apresentação pode levar o usuário a concluir que não existem produtos, quando a operação recebeu uma falha do serviço. A experiência desejada precisa ser confirmada com os requisitos do produto; não foi demonstrado que a interface viole um requisito formal.

### Precondições

- Ambiente preparado conforme o [setup](setup.md), com Chromium no Windows e PowerShell.
- Aplicação pública acessível e produtos iniciais carregados.
- [Fixture de erro](../fixtures/internal_server_error.json) disponível.
- Busca de `hammer` direcionada ao endpoint `/products/search` da API configurada.
- Uma resposta interceptada na Page com status 500, `times=1` e corpo da fixture.

### Passos de reprodução

1. Abrir a aplicação em novo Browser, Context e Page.
2. Aguardar pelo menos um produto visível e preencher o campo com `hammer`.
3. Configurar a regra de resposta simulada HTTP 500 na Page.
4. Registrar a espera pela resposta, identificando URL, método `QUERY` e payload `q=hammer`.
5. Submeter a busca e confirmar o status 500 capturado.
6. Antes do fechamento do navegador, observar título, contador e mensagens da área de resultados.

O [cenário oficial](../tests/network/network_resilience.robot) reproduz a falha e valida status e remoção de produtos:

```powershell
python -m robot --outputdir results/network_resilience tests/network/network_resilience.robot
```

Esse comando não pausa a execução nem registra automaticamente a observação visual descrita neste achado. Para inspecionar antes do teardown, utilizar um probe local em `sandbox/`; probes e artefatos são ignorados pelo Git. A execução oficial isolada não confirma todos os aspectos do RNL-001.

### Evidências disponíveis

#### Evidência visual

![Estado da interface após resposta HTTP 500 simulada](evidence/rnl-001/http500-page.png)

*Figura 1. Estado observado após a injeção de uma resposta HTTP 500 na busca por hammer. A interface apresenta a falha como ausência de resultados, com contador zero e sem mensagem específica de erro identificada no estado capturado.*

A captura original foi preservada sem edição. A inspeção visual anterior à cópia não identificou informações pessoais, credenciais ou outros dados sensíveis. A imagem documenta o estado da interface; a confirmação do status HTTP e da interceptação depende dos logs relacionados abaixo.

#### Artefatos complementares locais

| Evidência local | Conteúdo e limite |
| --- | --- |
| `results/http500_observe/http500-page.png` | Captura exploratória anterior ao teardown, com título, contador e texto de ausência de produtos. |
| `results/http500_observe/observation.json` | Leitura exploratória do DOM corroborando os textos; não é assertion do cenário oficial. |
| `results/http500_observe/playwright-log.txt` | Regra aplicada a `QUERY` no endpoint da busca. |
| `results/http500_review/individual/output.xml` | Status HTTP 500 e zero produtos renderizados aprovados. |
| `results/http500_review/combined/output.xml` | Referência de quatro testes aprovados, incluindo HTTP 500. |
| `results/http500_review/combined/playwright-log.txt` | Aplicação da regra à requisição `QUERY` e captura da resposta 500, linhas 156 e 157 na revisão registrada. |

A captura selecionada em `docs/evidence/rnl-001/http500-page.png` está preparada para versionamento e exibição no GitHub. Os artefatos complementares em `results/` permanecem locais e não acompanham o clone. Os paths da tabela descrevem os registros da investigação, sem criar links quebrados para artefatos ausentes do repositório. Novas execuções podem substituir arquivos locais e alterar linhas e IDs.

### Observação versus automação

**Observação visual/exploratória:** título da busca, contador zero, texto de ausência de produtos e ausência de mensagem específica de erro no estado inspecionado.

**Assertions oficiais:** status HTTP igual a 500 e quantidade de produtos renderizados igual a zero, após precondição com produtos visíveis. A automação não exige mensagem de erro, não verifica o título ou contador nesse cenário e não testa recuperação. Portanto, o teste pode passar enquanto o potencial problema de comunicação permanece.

### Limitações

- Resultado observado para um termo, uma resposta e uma versão da aplicação pública; não estabelece comportamento universal.
- Falha injetada no navegador, sem comprovar uma falha real do backend.
- Interceptação parcial: o restante do carregamento permanece externo.
- Ausência de mensagem específica verificada no estado inspecionado, sem monitoramento contínuo para mensagens transitórias.
- Requisitos de produto e critérios de UX ainda não confirmados.
- Error Recovery, nova tentativa, latência e falhas de conexão não cobertos.

### Recomendações

1. Confirmar com produto e UX o comportamento esperado para respostas 5xx.
2. Distinguir visualmente falha do serviço e coleção vazia, conforme os requisitos aprovados.
3. Definir mensagem acessível e comportamento esperado dos controles e de uma eventual nova tentativa.
4. Após essa definição, adicionar assertions específicas de comunicação do erro e um experimento separado de recuperação.
5. Preservar os artefatos relevantes antes de sobrescrever os diretórios de execução.

Não há correção de aplicação ou ampliação da automação incluída neste registro. Consulte o [experimento HTTP 500](experiments.md) e a [estratégia de testes](test-strategy.md) para a cobertura atual.
