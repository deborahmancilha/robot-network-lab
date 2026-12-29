*** Settings ***
Library    Browser
Test Teardown    Close Browser

*** Variables ***
${BASE_URL}         https://practicesoftwaretesting.com/
${SEARCH_INPUT}     css=[data-test="search-query"]
${SEARCH_BUTTON}    css=[data-test="search-submit"]
${SEARCH_RESULT_TITLE}    css=[data-test="search-caption"]
${SEARCH_RESULT_COUNT}    css=[data-test="search-result-count"]
${PRODUCT_ITEMS}    css=[data-test="product-name"]
${EMPTY_SEARCH_FIXTURE}    ${CURDIR}/../fixtures/empty_search.json

*** Test Cases ***
Validar estado vazio da busca com resposta simulada
    New Browser    chromium    headless=${False}
    New Context
    New Page    ${BASE_URL}
    Wait For Elements State    ${PRODUCT_ITEMS} >> nth=0    visible
    Fill Text    ${SEARCH_INPUT}    hammer
    Mock Responses
    ...    https://api.practicesoftwaretesting.com/products/search
    ...    status=200
    ...    path=${EMPTY_SEARCH_FIXTURE}
    ...    times=1
    ...    on=Page
    ${promise}=    Promise To    Wait For Response
    ...    matcher=response => response.url() === 'https://api.practicesoftwaretesting.com/products/search' && response.request().method() === 'QUERY' && response.request().postDataJSON()?.q === 'hammer'
    ...    timeout=15s

    Click    ${SEARCH_BUTTON}

    ${response}=    Wait For    ${promise}
    Should Be Equal As Integers    ${response.status}    200
    Should Be Equal As Integers    ${response.body}[total]    0

    ${page_count}=    Get Length    ${response.body}[data]
    Should Be Equal As Integers    ${page_count}    0

    Wait For Elements State    ${SEARCH_RESULT_TITLE}    visible
    Get Text    ${SEARCH_RESULT_TITLE}    ==    Searched for: hammer
    Get Text    ${SEARCH_RESULT_COUNT}    ==    0 products found for 'hammer'
    Get Element Count    ${PRODUCT_ITEMS}    ==    0
