*** Settings ***
Library    Browser
Resource    ../../config/settings.resource

*** Variables ***
${SEARCH_HTTP_METHOD}    QUERY

*** Keywords ***
Obter endpoint da busca
    ${endpoint}=    Evaluate    $API_BASE_URL.rstrip('/') + '/products/search'
    RETURN    ${endpoint}

Construir matcher da resposta de busca
    [Arguments]    ${search_term}
    ${endpoint}=    Obter endpoint da busca
    ${matcher}=    Evaluate
    ...    'response => response.url() === %s && response.request().method() === %s && response.request().postDataJSON()?.q === %s' % (json.dumps($endpoint), json.dumps($SEARCH_HTTP_METHOD), json.dumps($search_term))
    ...    modules=json
    RETURN    ${matcher}

Registrar espera pela resposta de busca
    [Arguments]    ${search_term}    ${timeout}=15s
    ${matcher}=    Construir matcher da resposta de busca    ${search_term}
    ${promise}=    Promise To    Wait For Response    matcher=${matcher}    timeout=${timeout}
    RETURN    ${promise}

Aguardar resposta de busca
    [Arguments]    ${promise}
    ${response}=    Wait For    ${promise}
    RETURN    ${response}

Configurar resposta simulada da busca
    [Documentation]    Retorna o ID da regra. A regra termina ao consumir times, fechar Page/Context ou por remoção explícita. O matcher de interceptação é uma URL, não uma função Response.
    [Arguments]    ${fixture_path}    ${status}    ${times}=1    ${on}=Page
    ${endpoint}=    Obter endpoint da busca
    ${rule_id}=    Mock Responses    ${endpoint}
    ...    status=${status}    path=${fixture_path}    times=${times}    on=${on}
    RETURN    ${rule_id}

Validar status HTTP da busca
    [Arguments]    ${response}    ${expected_status}
    Should Be Equal As Integers    ${response.status}    ${expected_status}

Obter quantidades da resposta de busca
    [Arguments]    ${response}
    ${api_total}=    Set Variable    ${response.body}[total]
    ${page_count}=    Get Length    ${response.body}[data]
    RETURN    ${api_total}    ${page_count}
