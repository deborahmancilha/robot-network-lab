*** Settings ***
Resource    ../resources/common/browser.resource
Resource    ../resources/pages/search_page.resource
Test Setup    Preparar navegador para o teste    ${BASE_URL}
Test Teardown    Encerrar recursos do navegador

*** Test Cases ***
Validar comunicação HTTP na busca de produtos
    Aguardar carregamento inicial dos produtos
    Preencher campo de busca    hammer
    ${promise}=    Promise To    Wait For Response
    ...    matcher=response => response.url() === 'https://api.practicesoftwaretesting.com/products/search' && response.request().method() === 'QUERY' && response.request().postDataJSON()?.q === 'hammer'
    ...    timeout=15s

    Submeter busca

    ${response}=    Wait For    ${promise}
    Should Be Equal As Integers    ${response.status}    200
    Validar título da busca    Searched for: hammer
    ${api_total}=    Set Variable    ${response.body}[total]
    ${page_count}=    Get Length    ${response.body}[data]
    Validar texto da quantidade de resultados    ${api_total} products found for 'hammer'
    Validar quantidade de produtos renderizados    ${page_count}
