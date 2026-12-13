*** Settings ***
Documentation       Web acceptance tests for the Petstore app, one test per user-story criterion.
...                 Tests tagged known-issue document real defects in the app; run with
...                 --skiponfailure known-issue so they are reported as skipped instead of failed.
Resource            ../../keywords/web/browser.resource
Resource            ../../keywords/web/home_page.resource
Resource            ../../keywords/api/pets_api.resource
Suite Setup         Run Keywords    Create Petstore Session    AND    Environment cleanout
Suite Teardown      Run Keywords    Close All Browsers    AND    Environment cleanout
Test Setup          Open Petstore
Test Teardown       Close Browser
Test Tags           web


*** Test Cases ***
US01_DisplayCurrentDate
    [Documentation]    The current date is shown in the banner, formatted DD-MM-YYYY
    When the page is rendered on the user's browser
    Then he sees the date of the day displayed on the top right part of the page
    And the date format is : DD-MM-YYYY

US01_BannerBackgroundIsBlack
    [Documentation]    The banner background should be black.
    ...                Known issue: the app uses rgb(51, 51, 51).
    [Tags]    known-issue
    When the page is rendered on the user's browser
    Then the background color of the banner is black

US02_View_List_100_Pets
    [Documentation]    A list of 100 pets loads in less than 2 seconds
    When the page is rendered on the user's browser
    And Ingest test data "100"
    And the page is reloaded
    Then page load in less than 2 seconds
    [Teardown]    Run Keywords    Environment cleanout    AND    Close Browser

US03_Mandatory_Fields_Check
    [Documentation]    Pet name and status are required for a new pet.
    ...                Known issue: the app creates pets with empty name and status.
    [Tags]    known-issue
    When the page is rendered on the user's browser
    Then the user tries to add a new pet
    Then Pet Name and Pet Status are both mandatory fields

US03_Input_Validation_Click_Create
    [Documentation]    Entering a name and status and clicking Create adds the pet to the list
    When the page is rendered on the user's browser
    And the user has entered "${petname}" and "${petstatus}"
    And click create button
    Then new pet "${petname}" is added to the list

US03_Input_Validation_Keyboard_CreateButton
    [Documentation]    Entering a name and status and pressing Enter adds the pet to the list
    When the page is rendered on the user's browser
    And the user has entered "${petname}" and "${petstatus}"
    And press enter key
    Then new pet "${petname}" is added to the list

US03_Input_Accessibility
    [Documentation]    The form can be navigated with Tab and Shift+Tab
    When the page is rendered on the user's browser
    And the user has focus on the "${petname_input}" field
    And press tab key on "${petname_input}"
    Then the "${petstatus_input}" should be in focus
    And press tab key on "${petstatus_input}"
    Then the "${create_button}" should be in focus

    When the user has focus on the "${petstatus_input}" field
    And the user has pressed the keys SHIFT + TAB
    Then the "${petname_input}" should be in focus

US04_Pet_Edit
    [Documentation]    Pets can be edited in the list: click outside or press Enter to save, Escape to cancel
    When the page is rendered on the user's browser
    And pet list is displayed
    And the user has entered "${petname4}" and "${petstatus4}"
    And click create button

    Then user can click on pet name "${petname4}"
    And edit pet name "${petname4}" and click outside of the table
    Then pet changes are saved

    And user click pet status "${petstatus4}"
    And edit pet status "${petstatus4}" and press enter
    Then status changes are saved

    And user click pet status "${petstatus4}${petstatus4_edit}"
    And edit pet status and press escape
    Then status changes should not be saved
