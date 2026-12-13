*** Settings ***
Documentation    Keywords for the Petstore REST API (/api/pets), built on RequestsLibrary.
...              Requests use expected_status=any so that tests can assert on error codes themselves.
Library          RequestsLibrary
Library          Collections
Resource        ../../resources/config.resource
Resource         ../../resources/test_data.resource


*** Keywords ***
Create Petstore Session
    Create Session    petstore    ${API_URL}

# ---------- requests ----------

Get Pets
    ${response}=    GET On Session    petstore    /api/pets    expected_status=any
    Set Test Variable    ${response}

Get Pet ById
    [Arguments]    ${id}
    ${response}=    GET On Session    petstore    /api/pets/${id}    expected_status=any
    Set Test Variable    ${response}

Post Pet
    [Arguments]    ${id}    ${name}    ${status}
    ${pet}=    Pet Body    ${id}    ${name}    ${status}
    ${response}=    POST On Session    petstore    /api/pets    json=${pet}    expected_status=any
    Set Test Variable    ${response}

Update Pet "${id}" Status "${status}"
    ${current}=    GET On Session    petstore    /api/pets/${id}
    ${pet}=    Set Variable    ${current.json()}
    Set To Dictionary    ${pet}    status=${status}
    ${response}=    PUT On Session    petstore    /api/pets/${id}    json=${pet}    expected_status=any
    Set Test Variable    ${response}

Delete Pet by "${id}"
    ${response}=    DELETE On Session    petstore    /api/pets/${id}    expected_status=any
    Set Test Variable    ${response}

Delete Pet "${id}"
    [Documentation]    Clean-up helper: deletes a pet without touching ${response}.
    DELETE On Session    petstore    /api/pets/${id}    expected_status=any

# ---------- assertions ----------

HTTP Response Status Code Should Be "${code}"
    Should Be Equal As Integers    ${response.status_code}    ${code}

Response Body "${key}" Should Be "${value}"
    ${body}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${body}[${key}]    ${value}

Response Body Should Contain Data
    ${body}=    Set Variable    ${response.json()}
    Should Not Be Empty    ${body}

# ---------- test data ----------

Pet Body
    [Arguments]    ${id}    ${name}    ${status}
    ${pet}=    Create Dictionary    id=${{ int($id) }}    name=${name}    status=${status}
    RETURN    ${pet}

Ingest test data "${number_pets}"
    [Documentation]    Adds pets with ids 1..number_pets, named "${api_name_prefix}+<id>".
    FOR    ${index}    IN RANGE    1    ${number_pets} + 1
        ${pet}=    Pet Body    ${index}    ${api_name_prefix}+${index}    Available
        POST On Session    petstore    /api/pets    json=${pet}
    END
    Log    ${number_pets} pets loaded

Environment cleanout
    [Documentation]    Deletes every pet, so each suite starts from an empty store.
    ...                Don't run the suites against an environment whose data you want to keep.
    ${response}=    GET On Session    petstore    /api/pets
    ${pets}=    Set Variable    ${response.json()}
    FOR    ${pet}    IN    @{pets}
        DELETE On Session    petstore    /api/pets/${pet}[id]
    END
    Log    Environment cleaned out
