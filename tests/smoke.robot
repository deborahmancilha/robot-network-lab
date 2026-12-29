*** Settings ***
Library    Browser
Test Teardown    Close Browser

*** Test Cases ***
Validar funcionamento do ambiente web
    New Browser    chromium    headless=${False}
    New Context
    New Page    about:blank
    Get Url    ==    about:blank