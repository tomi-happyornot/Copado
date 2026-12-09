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
    ClickText    General - New Business
    VerifyText    New Opportunity
    ClickText    Next
    UseModal    Off
    UseModal    On
    TypeText    *Opportunity Name    Test Partner Oppo
    ClickElement    /html[1]/body[1]/div[7]/div[1]/div[2]/div[1]/div[2]/div[1]/div[1]/records-modal-lwc-detail-panel-wrapper[1]/div[1]/records-record-layout-event-broker[1]/slot[1]/records-lwc-detail-panel[1]/records-base-record-form[1]/div[1]/div[2]/div[1]/div[1]/records-lwc-record-layout[1]/forcegenerated-detailpanel_opportunity___012qa000003dprsya2___full___create___recordlayout2[1]/records-record-layout-block[1]/slot[1]/records-record-layout-section[1]/div[1]/div[1]/div[1]/slot[1]/records-record-layout-row[2]/slot[1]/records-record-layout-item[1]/div[1]/span[1]/slot[1]/records-record-layout-lookup[1]/lightning-lookup[1]/lightning-lookup-desktop[1]/lightning-grouped-combobox[1]/div[1]/div[1]/lightning-base-combobox[1]/div[1]/div[1]/div[1]
    ComboBox    Search Accounts...    Aim Mining Corporation
    PickList    *Service Type    New Rollout
    ClickText    Select a date for Close Date
