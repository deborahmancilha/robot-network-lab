Language: pt-BR

*** Settings ***
Resource    ../../resources/common/browser.resource
Resource    ../../resources/steps/search_steps.resource
Test Setup    Preparar navegador para o teste    ${BASE_URL}
Test Teardown    Encerrar recursos do navegador
Test Tags    integration    network    external

*** Test Cases ***
Validar comunicação HTTP na busca de produtos
    Dado que os produtos estão disponíveis e o campo de busca contém    hammer
    ${response}=    Quando realizo a busca por    hammer
    Então o status HTTP da resposta deve ser    200    ${response}
    E a interface deve apresentar a busca e as quantidades retornadas pela API
    ...    ${response}    Searched for: hammer    hammer
