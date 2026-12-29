Language: pt-BR

*** Settings ***
Resource    ../../resources/common/browser.resource
Resource    ../../resources/steps/search_steps.resource
Test Setup    Preparar navegador para o teste    ${BASE_URL}
Test Teardown    Encerrar recursos do navegador
Test Tags    integration    network    external

*** Test Cases ***
Validar comunicação HTTP na busca de produtos
    Dado que os produtos estão disponíveis para buscar    hammer
    ${response}=    Quando realizo a busca e capturo sua resposta    hammer
    Então Validar status HTTP da busca    ${response}    200
    E a interface deve corresponder às quantidades da resposta
    ...    ${response}    Searched for: hammer    hammer
