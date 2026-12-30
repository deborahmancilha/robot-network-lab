Language: pt-BR

*** Settings ***
Resource    ../pages/search_page.resource
Resource    ../network/search_network.resource

*** Keywords ***
que os produtos estão disponíveis e o campo de busca contém
    [Arguments]    ${search_term}
    Aguardar carregamento inicial dos produtos
    Preencher campo de busca    ${search_term}

que a busca está configurada para retornar uma coleção vazia
    [Documentation]    A fixture fornecida deve representar uma coleção vazia, comprovada pelas assertions do cenário. Preserva os parâmetros e retorna o ID da regra.
    [Arguments]    ${fixture_path}    ${status}    ${times}=1    ${on}=Page
    ${rule_id}=    Configurar resposta simulada da busca    ${fixture_path}
    ...    status=${status}    times=${times}    on=${on}
    RETURN    ${rule_id}

realizo a busca por
    [Arguments]    ${search_term}
    ${promise}=    Registrar espera pela resposta de busca    ${search_term}
    Submeter busca
    ${response}=    Aguardar resposta de busca    ${promise}
    RETURN    ${response}

o status HTTP da resposta deve ser
    [Arguments]    ${expected_status}    ${response}
    Validar status HTTP da busca    ${response}    ${expected_status}

a interface deve apresentar a busca e as quantidades retornadas pela API
    [Arguments]    ${response}    ${expected_title}    ${search_term}
    Validar título da busca    ${expected_title}
    ${api_total}    ${page_count}=    Obter quantidades da resposta de busca    ${response}
    Validar texto da quantidade de resultados    ${api_total} products found for '${search_term}'
    Validar quantidade de produtos renderizados    ${page_count}

a resposta deve informar o total e a quantidade de produtos da página
    [Arguments]    ${response}    ${expected_total}    ${expected_page_count}
    ${api_total}    ${page_count}=    Obter quantidades da resposta de busca    ${response}
    Should Be Equal As Integers    ${api_total}    ${expected_total}
    Should Be Equal As Integers    ${page_count}    ${expected_page_count}

a interface deve exibir o título, o resumo e a quantidade esperados
    [Arguments]    ${expected_title}    ${expected_text}    ${expected_count}
    Validar título da busca    ${expected_title}
    Validar texto da quantidade de resultados    ${expected_text}
    Validar quantidade de produtos renderizados    ${expected_count}

que a busca está configurada para retornar uma falha HTTP
    [Arguments]    ${fixture_path}    ${status}    ${times}=1    ${on}=Page
    ${rule_id}=    Configurar resposta simulada da busca
    ...    ${fixture_path}
    ...    status=${status}
    ...    times=${times}
    ...    on=${on}
    RETURN    ${rule_id}

a quantidade de produtos renderizados deve ser
    [Arguments]    ${expected_count}
    Validar quantidade de produtos renderizados    ${expected_count}
