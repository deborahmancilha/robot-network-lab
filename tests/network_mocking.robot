*** Settings ***
Resource    ../resources/common/browser.resource
Resource    ../resources/pages/search_page.resource
Resource    ../resources/network/search_network.resource
Test Setup    Preparar navegador para o teste    ${BASE_URL}
Test Teardown    Encerrar recursos do navegador

*** Variables ***
${EMPTY_SEARCH_FIXTURE}    ${CURDIR}/../fixtures/empty_search.json

*** Test Cases ***
Validar estado vazio da busca com resposta simulada
    Aguardar carregamento inicial dos produtos
    Preencher campo de busca    hammer
    ${rule_id}=    Configurar resposta simulada da busca    ${EMPTY_SEARCH_FIXTURE}
    ...    status=200    times=1    on=Page
    ${promise}=    Registrar espera pela resposta de busca    hammer

    Submeter busca

    ${response}=    Aguardar resposta de busca    ${promise}
    Validar status HTTP da busca    ${response}    200
    ${api_total}    ${page_count}=    Obter quantidades da resposta de busca    ${response}
    Should Be Equal As Integers    ${api_total}    0
    Should Be Equal As Integers    ${page_count}    0

    Validar título da busca    Searched for: hammer
    Validar texto da quantidade de resultados    0 products found for 'hammer'
    Validar quantidade de produtos renderizados    0
