*** Settings ***
Resource    ../resources/common/browser.resource
Resource    ../resources/pages/search_page.resource
Resource    ../resources/network/search_network.resource
Test Setup    Preparar navegador para o teste    ${BASE_URL}
Test Teardown    Encerrar recursos do navegador

*** Test Cases ***
Validar comunicação HTTP na busca de produtos
    Aguardar carregamento inicial dos produtos
    Preencher campo de busca    hammer
    ${promise}=    Registrar espera pela resposta de busca    hammer

    Submeter busca

    ${response}=    Aguardar resposta de busca    ${promise}
    Validar status HTTP da busca    ${response}    200
    Validar título da busca    Searched for: hammer
    ${api_total}    ${page_count}=    Obter quantidades da resposta de busca    ${response}
    Validar texto da quantidade de resultados    ${api_total} products found for 'hammer'
    Validar quantidade de produtos renderizados    ${page_count}
