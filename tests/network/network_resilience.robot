Language: pt-BR

*** Settings ***
Resource    ../../resources/common/browser.resource
Resource    ../../resources/steps/search_steps.resource

Test Setup       Preparar navegador para o teste    ${BASE_URL}
Test Teardown    Encerrar recursos do navegador
Test Tags        network    mocking    resilience    external

*** Variables ***
${ERROR_FIXTURE}    ${CURDIR}/../../fixtures/internal_server_error.json

*** Test Cases ***
Verificar remoção dos produtos anteriores após erro HTTP 500
    Dado que os produtos estão disponíveis e o campo de busca contém    hammer

    ${rule_id}=    E que a busca está configurada para retornar uma falha HTTP
    ...    ${ERROR_FIXTURE}    status=500    times=1    on=Page

    ${response}=    Quando realizo a busca por    hammer

    Então o status HTTP da resposta deve ser    500    ${response}
    E a quantidade de produtos renderizados deve ser    0