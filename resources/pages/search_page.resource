*** Settings ***
Library    Browser

*** Variables ***
${SEARCH_INPUT}           css=[data-test="search-query"]
${SEARCH_BUTTON}          css=[data-test="search-submit"]
${SEARCH_RESULT_TITLE}    css=[data-test="search-caption"]
${SEARCH_RESULT_COUNT}    css=[data-test="search-result-count"]
${PRODUCT_ITEMS}          css=[data-test="product-name"]

*** Keywords ***
Aguardar carregamento inicial dos produtos
    Wait For Elements State    ${PRODUCT_ITEMS} >> nth=0    visible

Preencher campo de busca
    [Arguments]    ${search_term}
    Fill Text    ${SEARCH_INPUT}    ${search_term}

Submeter busca
    Click    ${SEARCH_BUTTON}

Validar título da busca
    [Arguments]    ${expected_title}
    Wait For Elements State    ${SEARCH_RESULT_TITLE}    visible
    Get Text    ${SEARCH_RESULT_TITLE}    ==    ${expected_title}

Validar texto da quantidade de resultados
    [Arguments]    ${expected_text}
    Get Text    ${SEARCH_RESULT_COUNT}    ==    ${expected_text}

Validar quantidade de produtos renderizados
    [Arguments]    ${expected_count}
    Get Element Count    ${PRODUCT_ITEMS}    ==    ${expected_count}
