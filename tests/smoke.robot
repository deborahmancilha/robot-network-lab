*** Settings ***
Resource    ../resources/common/browser.resource
Test Setup    Preparar navegador para o teste    about:blank
Test Teardown    Encerrar recursos do navegador

*** Test Cases ***
Validar funcionamento do ambiente web
    Get Url    ==    about:blank
