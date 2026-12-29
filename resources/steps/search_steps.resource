Language: pt-BR

*** Settings ***
Resource    ../pages/search_page.resource
Resource    ../network/search_network.resource

*** Keywords ***
que os produtos estão disponíveis para buscar
    [Arguments]    ${search_term}
    Aguardar carregamento inicial dos produtos
    Preencher campo de busca    ${search_term}

realizo a busca e capturo sua resposta
    [Arguments]    ${search_term}
    ${promise}=    Registrar espera pela resposta de busca    ${search_term}
    Submeter busca
    ${response}=    Aguardar resposta de busca    ${promise}
    RETURN    ${response}

a interface deve corresponder às quantidades da resposta
    [Arguments]    ${response}    ${expected_title}    ${search_term}
    Validar título da busca    ${expected_title}
    ${api_total}    ${page_count}=    Obter quantidades da resposta de busca    ${response}
    Validar texto da quantidade de resultados    ${api_total} products found for '${search_term}'
    Validar quantidade de produtos renderizados    ${page_count}

a resposta deve conter as quantidades
    [Arguments]    ${response}    ${expected_total}    ${expected_page_count}
    ${api_total}    ${page_count}=    Obter quantidades da resposta de busca    ${response}
    Should Be Equal As Integers    ${api_total}    ${expected_total}
    Should Be Equal As Integers    ${page_count}    ${expected_page_count}

a interface deve apresentar os resultados esperados
    [Arguments]    ${expected_title}    ${expected_text}    ${expected_count}
    Validar título da busca    ${expected_title}
    Validar texto da quantidade de resultados    ${expected_text}
    Validar quantidade de produtos renderizados    ${expected_count}
