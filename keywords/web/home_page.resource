*** Settings ***
Documentation    Keywords for the Petstore home page, worded to match the user stories.
Library          SeleniumLibrary
Library          DateTime
Resource         locators.resource
Resource         ../../resources/test_data.resource


*** Keywords ***
The page is rendered on the user's browser
    Wait Until Element Is Visible    ${create_button}    5s

# ---------- US01 banner ----------

He sees the date of the day displayed on the top right part of the page
    Element Should Contain    ${container}    Hello stranger

The date format is : DD-MM-YYYY
    ${current_date}=    Get Current Date    result_format=%d-%m-%Y
    Element Text Should Be    ${banner_date}    ${current_date}

The background color of the banner is black
    ${background_color}=    Execute Javascript
    ...    return getComputedStyle(document.querySelector('.assignment-masthead')).backgroundColor
    Should Be Equal As Strings    ${background_color}    rgb(0, 0, 0)

# ---------- US03 create ----------

The user tries to add a new pet
    Click Button    ${create_button}

Pet Name and Pet Status are both mandatory fields
    Page Should Contain    Pet Name is required
    Page Should Contain    Pet Status is required

The user has entered "${name}" and "${status}"
    Wait Until Element Is Enabled    ${petname_input}
    Input Text    ${petname_input}    ${name}
    Input Text    ${petstatus_input}    ${status}

Click create button
    Click Button    ${create_button}

Press enter key
    Press Keys    ${petstatus_input}    ENTER

New pet "${name}" is added to the list
    Wait Until Element Contains    ${pet_table}    ${name}    5s

# ---------- US03 accessibility ----------

The user has focus on the "${field}" field
    Set Focus To Element    ${field}

Press tab key on "${field}"
    Press Keys    ${field}    TAB

The "${field}" should be in focus
    Element Should Be Focused    ${field}

The user has pressed the keys SHIFT + TAB
    # Sent to the focused element. Passing a locator would click that element first.
    Press Keys    ${None}    SHIFT+TAB

# ---------- US02 list / US04 edit ----------

Pet list is displayed
    Page Should Contain Element    ${pet_list}

User can click on pet name "${name}"
    Wait Until Element Is Visible    xpath:(//*[.='${name}'])[1]    5s
    Click Element    xpath:(//*[.='${name}'])[1]

User click pet status "${status}"
    Wait Until Element Is Visible    xpath:(//*[.='${status}'])[1]    5s
    Click Element    xpath:(//*[.='${status}'])[1]

Edit pet name "${name}" and click outside of the table
    Wait Until Element Is Visible    ${edit_name_input}
    Input Text    ${edit_name_input}    ${petname4_edit}    clear=False
    Click Element    ${outside_table}

Pet changes are saved
    Wait Until Element Contains    ${pet_table}    ${petname4}${petname4_edit}    5s

Edit pet status "${status}" and press enter
    Wait Until Element Is Visible    ${edit_status_input}
    Input Text    ${edit_status_input}    ${petstatus4_edit}    clear=False
    Press Keys    ${edit_status_input}    ENTER

Status changes are saved
    Wait Until Element Contains    ${pet_table}    ${petstatus4}${petstatus4_edit}    5s

Edit pet status and press escape
    Wait Until Element Is Visible    ${edit_status_input}
    Input Text    ${edit_status_input}    those Changes should not be saved    clear=False
    Press Keys    ${edit_status_input}    ESC

Status changes should not be saved
    Page Should Not Contain    Changes should not be saved
    # Reload to prove nothing was sent to the server either.
    Reload Page
    Wait Until Element Contains    ${pet_table}    ${petstatus4}${petstatus4_edit}    5s
    Page Should Not Contain    Changes should not be saved

The page is reloaded
    Reload Page

Page load in less than 2 seconds
    # The 100th row must be visible within 2 seconds of the reload.
    Wait Until Element Is Visible    xpath:(//tr[contains(@class,'pet-item')])[100]    2s
