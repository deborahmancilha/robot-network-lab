![Projeto em desenvolvimento](assets/wip.webp)

# Robot Network Lab

Projeto de estudo e portfólio em engenharia de automação web avançada com Robot Framework Browser. O objetivo é explorar network interception, API mocking, sincronização, injeção controlada de falhas e resiliência de interfaces web por meio de cenários incrementais e reproduzíveis.

## Stack proposta

- Python 3.12.
- Robot Framework 7.5.1.
- Robot Framework Browser 21.1.1, com instalação tradicional e integração com Playwright.
- Node.js 22 e npm.

## Status

O ambiente virtual `.venv` foi validado com Python 3.12.10 no Windows PowerShell. Robot Framework 7.5.1 e Browser 21.1.1 estão instalados. O smoke test do Chromium e o CT01 de Network Baseline foram aprovados. O CT01 verifica a resposta HTTP da busca de produtos e sua consistência com a interface. API mocking, injeção de falhas e testes de resiliência ainda não foram implementados.

Consulte o [guia de preparação do ambiente](docs/setup.md) para os procedimentos validados e as etapas pendentes.

Os [experimentos técnicos](docs/experiments.md) registram os cenários implementados, suas estratégias, resultados e limitações.

## Convenções

A documentação é escrita em português brasileiro. Termos técnicos consagrados e nomes de arquivos, diretórios, funções, variáveis e keywords autorais são mantidos em inglês. Nomes e descrições dos casos de teste podem ser escritos em português.
