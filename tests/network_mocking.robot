*** Settings ***
Resource    ../resources/common/browser.resource
Resource    ../resources/pages/search_page.resource
Test Setup    Preparar navegador para o teste    ${BASE_URL}
Test Teardown    Encerrar recursos do navegador

*** Variables ***
${EMPTY_SEARCH_FIXTURE}    ${CURDIR}/../fixtures/empty_search.json

*** Test Cases ***
Validar estado vazio da busca com resposta simulada
    Aguardar carregamento inicial dos produtos
    Preencher campo de busca    hammer
    Mock Responses
    ...    https://api.practicesoftwaretesting.com/products/search
    ...    status=200
    ...    path=${EMPTY_SEARCH_FIXTURE}
    ...    times=1
    ...    on=Page
    ${promise}=    Promise To    Wait For Response
    ...    matcher=response => response.url() === 'https://api.practicesoftwaretesting.com/products/search' && response.request().method() === 'QUERY' && response.request().postDataJSON()?.q === 'hammer'
    ...    timeout=15s

    Submeter busca

    ${response}=    Wait For    ${promise}
    Should Be Equal As Integers    ${response.status}    200
    Should Be Equal As Integers    ${response.body}[total]    0

    ${page_count}=    Get Length    ${response.body}[data]
    Should Be Equal As Integers    ${page_count}    0

    Validar título da busca    Searched for: hammer
    Validar texto da quantidade de resultados    0 products found for 'hammer'
    Validar quantidade de produtos renderizados    0
