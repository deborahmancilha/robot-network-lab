*** Settings ***
Library    Browser
Resource    ../../config/settings.resource

*** Keywords ***
Inicializar navegador
    New Browser    ${BROWSER}    headless=${HEADLESS}

Criar contexto do navegador
    New Context

Criar página do navegador
    [Arguments]    ${url}=about:blank
    New Page    ${url}

Preparar navegador para o teste
    [Arguments]    ${url}=about:blank
    Inicializar navegador
    Criar contexto do navegador
    Criar página do navegador    ${url}

Encerrar recursos do navegador
    Close Browser
