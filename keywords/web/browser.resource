*** Settings ***
Documentation    Browser start-up. Selenium Manager downloads the matching driver, so no
...              chromedriver setup is needed.
Library          SeleniumLibrary
Resource         ../../resources/config.resource


*** Keywords ***
Open Petstore
    [Documentation]    Opens ${URL} in ${BROWSER} at ${WIDTH}x${HEIGHT}, headless when HEADLESS is true.
    ${options}=    Browser Options
    Open Browser    ${URL}    ${BROWSER}    options=${options}
    Set Window Size    ${WIDTH}    ${HEIGHT}

Browser Options
    IF    not ${HEADLESS}    RETURN    ${None}
    IF    '${BROWSER}' == 'firefox'    RETURN    add_argument("-headless")
    RETURN    add_argument("--headless=new")
