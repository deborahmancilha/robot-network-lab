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
    Dado que os produtos estão disponíveis para buscar    hammer
    ${rule_id}=    E Configurar resposta simulada da busca    ${EMPTY_SEARCH_FIXTURE}
    ...    status=200    times=1    on=Page
    ${response}=    Quando realizo a busca e capturo sua resposta    hammer
    Então Validar status HTTP da busca    ${response}    200
    E a resposta deve conter as quantidades    ${response}    0    0
    E a interface deve apresentar os resultados esperados
    ...    Searched for: hammer    0 products found for 'hammer'    0
