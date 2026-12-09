*** Settings ***
Library                         QForce
Resource                        ../resources/common.robot
Suite Setup                     Setup Browser
Suite Teardown                  End suite

*** Test Cases ***
Lead To Quote
    [Documentation]    Lead to Quote
    [Tags]             Lead    Opportunity    Quote
    
    JwtAuthenticate             ${jwt_client_id}            ${username}                 ${private_key}              sandbox=true
    JwtLogin

    GoToRecord                  0032000001MAZN5AAP
    
    ClickText    Log in to Experience as User
    UseModal    On
    VerifyText    Log in as Site User
    ClickText    Partner Community
    VerifyText    Welcome to the HappyOrNot Partner Community!
    ClickText    Existing Customers
    ClickText    Accounts
    UseTable     Account Name
    ClickCell    r2/c?Account Name                        tag=a

    VerifyText    Partner Account (Custom)
    #${AccountId}                        GetUrl          
    ${AccountName}                        GetFieldValue     Account Name
    

    ClickText    Opportunities
    ClickText    New
    UseModal    On
    VerifyText    New Opportunity
    ClickText    General - New Business
    ClickText    Next
    UseModal    Off
    UseModal    On
    TypeText    *Opportunity Name    Test Partner Oppo
    ComboBox    Search Accounts...    Aim Mining Corporation
    PickList    *Service Type    New Rollout
    ClickText    Select a date for Close Date
    ${CloseDate}                Get Current Date            increment=15 days           result_format=%d/%m/%Y
    TypeText                    Close Date        ${CloseDate}\t
    ${StartDate}                Get Current Date            increment=30 days            result_format=%d/%m/%Y
    ClickText                   Service Start Date          doubleclick=True
    TypeText                    Service Start Date          ${StartDate}\t

    PickList    *Measurement Type    Customer Satisfaction
    PickList    *Stage    Mutual Interest
    PickList    *Source    Other
    TypeText    Nr of Months    12

    ClickText    Save    partial_match=False
    VerifyText    Opportunity "Test Partner Oppo" was created.

