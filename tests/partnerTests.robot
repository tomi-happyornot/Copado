*** Settings ***
Library                QForce
Resource               ../resources/common.robot
Suite Setup            Setup Browser
Suite Teardown         End suite

*** Test Cases ***
Lead To Quote
    [Documentation]    Lead to Quote
    [Tags]             Lead                        Opportunity               Quote

    JwtAuthenticate    ${jwt_client_id}            ${username}               ${private_key}            sandbox=true
    JwtLogin

    GoToRecord         0032000001MAZN5AAP

    ClickText          Log in to Experience as User
    UseModal           On
    VerifyText         Log in as Site User
    ClickText          Partner Community
    VerifyText         Welcome to the HappyOrNot Partner Community!
    ClickText          Existing Customers
    ClickText          Accounts
    UseTable           Account Name
    ClickCell          r2/c?Account Name           tag=a

    VerifyText         Partner Account (Custom)
    #${AccountId}      GetUrl
    ${AccountName}     GetFieldValue               Account Name


    ClickText          Opportunities
    ClickText          New
    UseModal           On
    VerifyText         New Opportunity
    ClickText          General - New Business
    ClickText          Next
    UseModal           Off
    UseModal           On
    TypeText           *Opportunity Name           Test Partner Oppo
    ComboBox           Search Accounts...          Aim Mining Corporation
    PickList           *Service Type               New Rollout
    ClickText          Select a date for Close Date
    ${CloseDate}       Get Current Date            increment=15 days         result_format=%d/%m/%Y
    TypeText           Close Date                  ${CloseDate}\t
    ${StartDate}       Get Current Date            increment=30 days         result_format=%d/%m/%Y
    ClickText          Service Start Date          doubleclick=True
    TypeText           Service Start Date          ${StartDate}\t

    PickList           *Measurement Type           Customer Satisfaction
    PickList           *Stage                      Mutual Interest
    PickList           *Source                     Other
    TypeText           Nr of Months                12

    ClickText          Save                        partial_match=False
    VerifyText         Opportunity "Test Partner Oppo" was created.
    #                  ${OppoId}                   GetRecordIdFromUrl

Create Quote from Oppo
    GoToRecord         ${OppoId}

    ClickText          Show more actions
    ClickText          Create Quote (VF)
    UseModal           On
    VerifyText         Select Delivery Option
    ClickText          One shipping address for all items
    ClickText          Continue
    VerifyText         Selected Products
    ClickText          Add Product
    UseModal           Off

    #Main Product Selection Screen
    VerifyText         Select Product Type

    UseModal           On                          //lightning-modal
    ClickText          Main Product
    ClickText          Next

    VerifyText         Select Main Product
    ScrollTo           SMILEY-TERMINAL-PIPE-LEG
    Click Text         Smiley Terminal Pipe Leg
    ClickText          Next                        partial_match=False

    VerifyText         Selected: Smiley Terminal Pipe Leg
    ClickText          Add                         partial_match=False
    UseModal           Off

    VerifyText         SETUP-TERMINAL-PIPE-LEG
    VerifyText         TERMINAL-SUBSCRIPTION-PROFESSIONAL-ANNUAL
    VerifyText         40% (+5% for 2+ years)

    ClickText          Increase      
    VerifyText    2 
    VerifyText    40
    ScrollTo      Back anchor=Cancel
    
    ClickText          Save Quote

    

    VerifyText    Quote (Standard)
    VerifyField    Expiration Date    10/01/2027    partial_match=True
    VerifyField    End Date    8/01/2028    partial_match=True
    VerifyField    Status    Draft    partial_match=True
    ClickText    Start Sync
    UseModal    On
    VerifyText    Sync Quote (Standard)
    ClickText    Continue
    UseModal    Off
    ClickText    Show more actions
    ClickText    Submit for Approval (VF)
    VerifyText    Quote Approved
    VerifyText    Submit for Approval
    ClickText    Finish
    VerifyField    Status    Approved    partial_match=True
    

    ClickText    Test Partner Oppo    anchor=Stage
    VerifyField    Stage    Closed Won    partial_match=True

