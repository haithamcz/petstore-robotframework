*** Settings ***
Documentation       CRUD API tests to cover US05 - Exposing a REST API
Resource            ../../keywords/api/pets_api.resource
Suite Setup         Run Keywords
...                     Create Petstore Session    AND
...                     Environment cleanout    AND
...                     Ingest test data "5"
Suite Teardown      Environment cleanout
Test Tags           api


*** Test Cases ***
TestGetPets_200
    [Documentation]    Get all pets from the store (getPets)
    When Get Pets
    Then HTTP Response Status Code Should Be "200"
    And Response Body Should Contain Data

TestGetPetById_200
    [Documentation]    Get a pet by id (getPetById)
    When Get Pet ById    1
    Then HTTP Response Status Code Should Be "200"
    And Response Body "name" Should Be "${dog_name}"

TestGetPetById_404
    [Documentation]    Get a pet that doesn't exist
    When Get Pet ById    300
    Then HTTP Response Status Code Should Be "404"

TestPostPet_201
    [Documentation]    Add a new pet to the store (addPet)
    When Post Pet    ${id_dog}    ${dog_name_b}    ${status_a}
    Then HTTP Response Status Code Should Be "201"
    And Response Body "name" Should Be "${dog_name_b}"
    [Teardown]    Delete Pet "${id_dog}"

TestUpdatePet_200
    [Documentation]    Update a pet's status (updatePetWithForm)
    When Update Pet "1" Status "Not Available"
    Then HTTP Response Status Code Should Be "200"
    And Response Body "status" Should Be "Not Available"
    [Teardown]    Update Pet "1" Status "Available"

TestDeletePet_200
    [Documentation]    Delete a pet (deletePet)
    [Setup]    Post Pet    20001    Robin    Available
    When Delete Pet by "20001"
    Then HTTP Response Status Code Should Be "200"

TestDeletePet_404
    [Documentation]    Delete a pet that doesn't exist
    When Delete Pet by "3000"
    Then HTTP Response Status Code Should Be "404"
