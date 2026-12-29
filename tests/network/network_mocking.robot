Language: pt-BR

*** Settings ***
Resource    ../../resources/common/browser.resource
Resource    ../../resources/steps/search_steps.resource
Test Setup    Preparar navegador para o teste    ${BASE_URL}
Test Teardown    Encerrar recursos do navegador
Test Tags    network    mocking    external

*** Variables ***
${EMPTY_SEARCH_FIXTURE}    ${CURDIR}/../../fixtures/empty_search.json

*** Test Cases ***
Validar estado vazio da busca com resposta simulada
    Dado que os produtos estão disponíveis e o campo de busca contém    hammer
    ${rule_id}=    E que a busca está configurada para retornar uma coleção vazia    ${EMPTY_SEARCH_FIXTURE}
    ...    status=200    times=1    on=Page
    ${response}=    Quando realizo a busca por    hammer
    Então o status HTTP da resposta deve ser    200    ${response}
    E a resposta deve informar o total e a quantidade de produtos da página    ${response}    0    0
    E a interface deve exibir o título, o resumo e a quantidade esperados
    ...    Searched for: hammer    0 products found for 'hammer'    0
