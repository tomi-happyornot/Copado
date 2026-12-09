# NOTE: readme.txt contains important information you need to take into account
# before running this suite.

*** Settings ***
Library                         QForce
Resource                        ../resources/common.robot
Suite Setup                     Setup Browser
Suite Teardown                  End suite


*** Variables ***
${username}                     # SHOULD BE GIVEN IN CRT VARIABLES SECTION
${password}                     # SHOULD BE GIVEN IN CRT SENSITIVE VARIABLES SECTION
${login_url}                    # SHOULD BE GIVEN IN CRT VARIABLES SECTION              # Salesforce instance. NOTE: Should be overwritten in CRT variables
${jwt_client_id}                # SHOULD BE GIVEN IN CRT SENSITIVE VARIABLES SECTION
${private_key}                  # SHOULD BE GIVEN IN CRT SENSITIVE VARIABLES SECTION
${secret}                       ${NONE}                     # SHOULD BE GIVEN IN CRT SENSITIVE VARIABLES SECTION IF NON-ADMIN (OTP) MFA IS NEEDED


*** Test Cases ***
Entering A Lead US
    [tags]                      Lead
    #Appstate                   Home
    JwtAuthenticate             ${jwt_client_id}            ${username}                 ${private_key}              sandbox=true
    JwtLoginAs                  ethan.trainor@happy-or-not.com.fullcopy
    LaunchApp                   HON Sales (Lightning)
    ClickText                   Leads
    VerifyText                  Change Owner
    ClickText                   New                         partial_match=False
    VerifyText                  General Information
    UseModal                    On                          # Only find fields from open modal dialog
    ${FirstName}                First Name
    ${LastName}                 Last Name
    ${Company}                  Company

    Picklist                    Salutation                  Dr.
    TypeText                    First Name                  ${FirstName}
    TypeText                    Last Name                   ${LastName}
    Picklist                    Lead Status                 Open, to be contacted
    # generate random phone number, just as an example
    # NOTE: initialization of random number generator is done on suite setup
    ${rand_phone}=              Generate Random String      14                          [NUMBERS]
    # concatenate leading "+" and random numbers
    ${phone}=                   SetVariable                 +${rand_phone}
    TypeText                    Phone                       ${phone}                    First Name
    TypeText                    Company                     ${Company}                  Last Name
    TypeText                    Title                       Manager                     Address Information
    TypeText                    Email                       ${FirstName}.${LastName}@gmail.com                      Website
    TypeText                    Website                     https://www.${Company}.com/

    #Hard Coded Country
    ${Country}                  SetVariable                 United States
    PickList                    Country                     ${Country}

    #Random country
    #${Country}                 Random Picklist             Country

    Set Suite Variable          ${Country}
    Random PickList             Main Industry
    Random PickList             Sector


    Picklist                    Source                      Clay
    ClickText                   Save                        partial_match=False
    UseModal                    Off
    VerifyText                  was created

    # ClickText                 Details
    VerifyField                 Name                        Dr. ${FirstName} ${LastName}
    VerifyField                 Lead Status                 Open, to be contacted
    VerifyField                 Phone                       ${phone}
    VerifyField                 Company                     ${Company}
    ${CompanyTrim}              Remove String               ${Company}                  ${SPACE}                    ,
    VerifyField                 Website                     https://www.${Company}.com/
    ${Email}                    Convert To Lower Case       ${FirstName}.${LastName}@gmail.com
    VerifyField                 Email                       ${Email}

    # as an example, let's check Phone number format. Should be "+" and 14 numbers
    ${phone_num}=               GetFieldValue               Phone
    Should Match Regexp         ${phone_num}                ^[+]\\d{14}$
    ${LeadId}                   get record id from url
    Set Suite Variable          ${LeadId}
    # GoToRecord                ${LeadId}

    # just an example of using DateTime Library, let's just log today's date on the Log
    # ${date} =                 Get Current Date
    # Log                       Test run on: ${date}


    #                           DeleteRecord                Lead                        ${LeadId}

Converting Lead
    [Documentation]             HON Lead conversion
    [Tags]                      Lead                        Regression
    JwtAuthenticate             ${jwt_client_id}            ${username}                 ${private_key}              sandbox=true
    JwtLoginAs                  ethan.trainor@happy-or-not.com.fullcopy
    GoToRecord                  ${LeadId}
    VerifyText                  Convert To Oppo

    #Conver to Oppo flow

    ClickText                   Convert To Oppo
    VerifyText                  Does an Contact exist already for this Lead?
    ClickText                   Next
    VerifyText                  Does an Account exist already for this Lead?
    PickList                    *Main Industry              Other
    Picklist                    Sector                      Other
    Picklist                    *HON Account Size (Override)                            Medium
    ClickText                   Next

    VerifyText                  You are about to convert a Lead to an Opportunity.
    TypeText                    *Nr of Months               12
    ${CloseDate}                Get Current Date            increment=15 days           result_format=%b %-d, %Y
    TypeText                    Estimated Close Date        ${CloseDate}\t
    ${StartDate}                Get Current Date            increment=30 days           result_format=%b %-d, %Y

    #Double click to select existing value filled by setting Close Date
    ClickText                   Service Start Date          doubleclick=True
    TypeText                    Service Start Date          ${StartDate}\t

    ClickText                   Mutual Interest             anchor=Stage
    ClickText                   Mutual Interest             anchor=Measurement Type
    ClickText                   New Rollout                 anchor=Service Type
    ClickText                   New Rollout                 anchor=Back
    ClickText                   Convert
    VerifyText                  Lead successfully updated
    ClickText                   Updating Lead before Conversion
    VerifyText                  Lead converted successfully
    ClickText                   Converting Lead
    VerifyText                  Opportunity updated successfully
    ClickText                   Updating Opportunity after Conversion
    VerifyText                  Account updated successfully
    ClickText                   Updating Account after Conversion
    ClickText                   Done

    VerifyText                  Related List Quick Links
    ${OppoId}                   get record id from url
    Set Suite Variable          ${OppoId}
    #Checks on Created Opportunity
    VerifyStage                 Mutual Interest
    VerifyStageColor            Mutual Interest             navy
    VerifyField                 Opportunity Name            ${Company}                  partial_match=True
    VerifyField                 Opportunity Record Type     General - New Business      partial_match=True
    VerifyField                 Opportunity Currency        USD - U.S. Dollar           partial_match=True
    #Saving date variables to display format for comparison
    ${CloseDateVerify}          Convert Date                ${CloseDate}                date_format=%b %d, %Y       result_format=%-m/%-d/%Y
    ScrollTo                    Close Date                  anchor=2
    VerifyField                 Close Date                  ${CloseDateVerify}          partial_match=True
    ${StartDateVerify}          Convert Date                ${StartDate}                date_format=%b %d, %Y       result_format=%-m/%-d/%Y
    ScrollTo                    Service Start Date
    VerifyField                 Service Start Date          ${StartDateVerify}          partial_match=True
    ClickText                   All Data
    VerifyText                  Opportunity Information
    #Price Book validation - Could be changed to dynamic
    ScrollTo                    Price Book                  anchor=2
    VerifyField                 Price Book                  STANDARD-USD                tag=a                       partial_match=True


    ClickFieldValue             Account Name
    ${AccountId}                get record id from url
    ClickText                   Edit
    UseModal                    On
    TypeText                    Legal Street                Sunset Bulevard 666
    TypeText                    Legal City                  San Fansisco
    PickList                    Legal State/Province        California
    TypeText                    Legal Zip/Postal Code       94122
    ClickText                   Save                        partial_match=False
    JwtLoginAs                  anna.levaniemi@happy-or-not.com.fullcopy
    GoToRecord                  ${AccountId}
    ClickText                   All Data
    ClickText                   Edit
    PickList                    ERP Integration Status      In Sync
    ClickText                   Save                        partial_match=False
    UseModal                    Off

Edit Opportunity
    [Documentation]             HON Opportunity Edit
    [Tags]                      Opportunity
    # Add selection of opportunity ID to previous test and add here and validate
    JwtLoginAs                  ethan.trainor@happy-or-not.com.fullcopy
    GoToRecord                  ${OppoId}
    VerifyText                  Related List Quick Links

    ClickText                   Edit
    UseModal                    On
    TypeText                    Forecast ARR                15000
    ClickText                   Select a date for Close Date                            anchor=Ready for Renewal
    TypeText                    Description                 Here should be original customer message from Lea
    TypeText                    \#Nr of Smiley Device Subscriptions                     4                           anchor=Numbers
    ClickText                   Save                        partial_match=False
    UseModal                    Off

    #Verifying edits
    VerifyText                  Related List Quick Links
    ScrollTo                    Forecast ARR
    VerifyField                 Forecast ARR                USD 15,000.00
    ScrollTo                    \#Nr of Smiley Device Subscriptions
    VerifyField                 \#Nr of Smiley Device Subscriptions                     4                           partial_match=True

    VerifyText                  ${Company}

    ClickText                   All Data
    VerifyText                  Opportunity Information

    ScrollTo                    Price Book                  anchor=2
    ClickText                   Edit Price Book
    ClickText                   Clear Price Book Selection
    ComboBox                    Search Price Books...       STANDARD-USD
    ClickText                   Save


Create Quote for Existing Opportunity
    [Documentation]             Create Quote (Standard)
    [Tags]                      Quote(Standard)

    #Create Quote
    GoToRecord                  ${OppoId}
    VerifyText                  Related List Quick Links

    ClickText                   Create Quote
    UseModal                    On
    VerifyText                  Select Delivery Option
    ClickText                   One shipping address for all items
    ClickText                   Continue
    VerifyText                  Selected Products
    ClickText                   Add Product
    UseModal                    Off

    #Main Product Selection Screen
    VerifyText                  Select Product Type
    #Modal picked from UI element (inspect)
    UseModal                    On                          //lightning-modal
    ClickText                   Main Product
    ClickText                   Next

    VerifyText                  Select Main Product
    Click Text                  Smiley Digital
    ClickText                   Next                        partial_match=False

    VerifyText                  Selected: Smiley Digital
    ClickText                   Add                         partial_match=False
    UseModal                    Off

    #Back in Edit lines Main view
    VerifyText                  Selected Products

    VerifyText                  WEB-SMILEY-DIGITAL
    VerifyText                  SMILEY-DIGITAL-SETUP-FEE
    VerifyText                  WEB-SMILEY-SUB-LIST


    #ClickText                  Add Product
    #VerifyText                 Select Subproduct
    #VerifyText                 Smiley Touch Pipe Leg
    #ClickText                  Smiley Touch Pipe Leg
    #ClickText                  Next                        partial_match=False
    # VerifyText                Select Subproducts
    # ClickText                 Add                         partial_match=False
    # VerifyText                Create Quote
    # VerifyText                Selected Products
    ClickText                   Save Quote

    #Edit Quote and Sync it to Opportunity


    VerifyText                  Quote (Standard)
    VerifyField                 Status                      Draft                       partial_match=True
    ClickText                   Submit for Approval
    #Validate country and checkquote without approval requirement

    VerifyText                  Quote Approved
    ClickText                   Finish
    VerifyField                 Approval Status             Approved                    partial_match=True
    ClickText                   Start Sync
    UseModal                    On
    VerifyText                  Sync Quote (Standard)
    ClickText                   Continue
    UseModal                    Off
    VerifyField                 Syncing                     Syncing                     partial_match=True
    ClickText                   Document Generator
    UseModal                    On
    ClickText                   Select a template           anchor=Template
    ClickText                   HON Americas Order Form (HON_AmericasOrderFormPDF)
    ClickText                   Generate                    anchor=2
    UseModal                    Off

    #UseModal                   On
    ClickText                   Related
    VerifyText                  Quote Line Items
    ScrollTo                    Notes & Attachments
    ${Visible}                  IsText                      Quote Documents(1)          timeout=3
    IF                          not ${Visible}
        RefreshPage
        ClickText               Related
        VerifyText              Quote Line Items
        ScrollTo                Notes & Attachments
        VerifyText              Quote Documents(1)
    END
    # Not finding related list every time?
    ScrollTo                    HON_AmericasOrderFormPDF
    ClickText                   HON_AmericasOrderFormPDF    anchor=Document Name
    VerifyText                  HON_AmericasOrderFormPDF
    ClickFieldValue             Quote
    ClickText                   Related
    VerifyText                  Notes & Attachments
    ScrollTo                    HON_AmericasOrderFormPDF
    ClickItem                   HON_AmericasOrderFormPDF    anchor=Notes & Attachments
    VerifyText                  HON_AmericasOrderFormPDF

    # Set Library Search Order                              QVision                     QForce
    # #Open Downloads
    # HotKey                    ctrl                        j
    # VerifyText                Recent download history
    # ClickText                 .pdf                        anchor=Recent download history
    # ClickText                 100%
    # WriteText                 150\n
    # VerifyText                Exhibit A - Order Form
    # VerifyRow                 Date:                       Dec-3-2026
    # ClickText                 Address details
    # #HotKey                   pagedown
    # FOR                       ${i}                        IN RANGE                    10
    #                           ${visible}=                 IsText                      MASTER SUBSCRIPTION AGREEMENT
    #                           IF                          ${visible}
    #                           Exit For Loop
    #                           ELSE
    #                           # HotKey                    Down
    #                           HotKey                      pagedown
    #                           END
    # END
    # VerifyTableCell           Smiley Digital Setup Fee    Quantity                    1                           below=10                    above=10    left=5    right=5
    # VerifyTableCell           Smiley Digital Setup Fee    Start                       1/2/2027                    table_caption=Products and Services:
    # VerifyTableCell           Smiley Digital Subscription                             Order                       12                          table_caption=Products and Services:    left=5    right=5
    # #HotKey                   Down
    # Set Library Search Order                              QForce                      QVision
    # CloseOthers

    # Use PDF, how to find correct file to validate
    ${PdfName}                  GetText                     HON_AmericasOrderFormPDF
    Log To Console              ${PdfName}
    ClickText                   Download
    #Added pause here to wait for download to be ready
    Wait Until Keyword Succeeds                             30s                         2s                          UsePdf                      ${PdfName}
    ${PdfText}                  GetPdfText
    Log To Console              ${PdfText}
    VerifyPdfText               Exhibit A
    #Picking Table from PDF to separate variable
    ${TableText}                GetPdfText                  between=Products and Services???Recurring Annual Total
    Log To Console              ${TableText}
    #Saving rows as a list
    @{RowText}                  Split String                ${TableText}                Smiley
    Log To Console              ${RowText}[0]
    #Checking header row from table
    Should Contain              ${RowText}[0]               Product
    Should Contain              ${RowText}[0]               Quantity
    Should Contain              ${RowText}[0]               StartDate
    Should Contain              ${RowText}[0]               EndDate
    Should Contain              ${RowText}[0]               OrderTerm
    Should Contain              ${RowText}[0]               Type
    Should Contain              ${RowText}[0]               Annual / UnitPrice
    Should Contain              ${RowText}[0]               Total Price

    #1st Product row from pdf table
    Log To Console              ${RowText}[1]
    Should Contain              ${RowText}[1]               Digital Setup Fee
    #Finding original Opportunity start date from document
    Should Contain              ${RowText}[1]               ${StartDateVerify}

    #2nd Product row
    Log To Console              ${RowText}[2]
    Should Contain              ${RowText}[2]               Digital Subscription
    Should Contain              ${RowText}[2]               ${StartDateVerify}

    ClickText                   Close
    #UseModal                   Off


    ClickText                   Details
    ClickText                   Sent to Customer            anchor=Pending Signature
    ClickText                   Mark as Current Status
    ClickText                   Sent to Customer            anchor=Pending Signature
    VerifyField                 Status                      Sent to Customer            partial_match=True
    ${QuoteName}                GetFieldValue               Quote (Standard) Name
    ${QuoteArr}                 GetFieldValue               ARR
    ${QuoteId}                  get record id from url
    ClickFieldValue             Opportunity Name
    ScrollTo                    Quick Pricing & Numbers
    VerifyField                 ARR                         ${QuoteArr}                 partial_match=True
    #ClickText                  Quotes (Standard)

    GoToRecord                  ${QuoteId}


    ClickText                   Signed                      anchor=Pending Signature
    #ClickText                   Dismiss notification        anchor=Mark as Current Status
    ClickText                   Mark as Current Status
    VerifyText                  successful


    ClickFieldValue             Opportunity Name
    VerifyText                  Guidance for Success
    ClickText                   Related                     anchor=Details
    ScrollTo                    Orders                      anchor=Order Number
    VerifyText                  Orders\n(1)
    UseTable                    Order Number
    ClickCell                   r2/c?Order Number           tag=a


    VerifyField                 Order Start Date            1/7/2027                    partial_match=True
    ${OrderId}                  get record id from url
    JwtLoginAs                  anna.levaniemi@happy-or-not.com.fullcopy
    GoToRecord                  ${OrderId}

    VerifyField                 Order Start Date            7.1.2027                    partial_match=True
    VerifyField                 Activation Status           Draft                       partial_match=True
    ${OrderNumber}              GetFieldValue               Order Number
    ${OrderTotal}               GetFieldValue               Order Amount
    ClickText                   Edit
    UseModal                    On
    PickList                    *Activation Status          Activated
    # ClickCheckbox             TRIGGER - Create Delivery                               on
    ClickText                   Save                        partial_match=False
    UseModal                    Off
    ClickText                   Related
    ClickText                   Details
    ClickFieldValue             Contract Number
    VerifyField                 Activation Status           Activated                   partial_match=True
    ClickFieldValue             Order
    ClickText                   Edit
    UseModal                    On
    VerifyText                  Bill Now
    ScrollTo                    Bill Now                    anchor=PO Number
    ClickCheckbox               Bill Now                    On                          anchor=PO Number
    ClickText                   Save                        partial_match=False
    UseModal                    Off
    # VerifyText                Order ${OrderNumber} was saved.

    ClickText                   Related                     anchor=Details
    ScrollTo                    Invoices                    anchor=Updated
    ClickText                   INV-USX0
    SwitchWindow                NEW
    VerifyField                 Status                      Draft                       partial_match=True
    VerifyField                 HON Total Amount            ${OrderTotal}               partial_match=True
    ClickText                   Edit                        partial_match=False
    UseModal                    On
    VerifyField                 HON Total Amount            ${OrderTotal}               partial_match=True
    VerifyPickList              Status                      Posted
    PickList                    Status                      Posted
    ClickText                   Save                        partial_match=False
    VerifyField                 ERP Integration Status      Fresh



Entering A Lead EMEA
    [tags]                      Lead                        Emea
    #Appstate                   Home
    JwtAuthenticate             ${jwt_client_id}            ${username}                 ${private_key}              sandbox=true
    JwtLoginAs                  arvi.vaananen@happy-or-not.com.fullcopy
    LaunchApp                   HON Sales (Lightning)
    ClickText                   Leads
    VerifyText                  Change Owner
    ClickText                   New                         partial_match=False
    VerifyText                  General Information
    UseModal                    On                          # Only find fields from open modal dialog
    ${FirstName}                First Name
    ${LastName}                 Last Name
    ${Company}                  Company

    Picklist                    Salutation                  Dr.
    TypeText                    First Name                  ${FirstName}
    TypeText                    Last Name                   ${LastName}
    Picklist                    Lead Status                 Open, to be contacted
    # generate random phone number, just as an example
    # NOTE: initialization of random number generator is done on suite setup
    ${rand_phone}=              Generate Random String      14                          [NUMBERS]
    # concatenate leading "+" and random numbers
    ${phone}=                   SetVariable                 +${rand_phone}
    TypeText                    Phone                       ${phone}                    First Name
    TypeText                    Company                     ${Company}                  Last Name
    TypeText                    Title                       Manager                     Address Information
    TypeText                    Email                       ${FirstName}.${LastName}@gmail.com                      Website
    TypeText                    Website                     https://www.${Company}.com/

    #Hard Coded Country
    ${Country}                  SetVariable                 Finland
    PickList                    Country                     ${Country}

    #Random country
    #${Country}                 Random Picklist             Country

    Set Suite Variable          ${Country}
    Random PickList             Main Industry
    Random PickList             Sector


    Picklist                    Source                      Clay
    ClickText                   Save                        partial_match=False
    UseModal                    Off
    VerifyText                  was created

    # ClickText                 Details
    VerifyField                 Name                        Dr. ${FirstName} ${LastName}
    VerifyField                 Lead Status                 Open, to be contacted
    VerifyField                 Phone                       ${phone}
    VerifyField                 Company                     ${Company}
    ${CompanyTrim}              Remove String               ${Company}                  ${SPACE}                    ,
    VerifyField                 Website                     https://www.${Company}.com/
    ${Email}                    Convert To Lower Case       ${FirstName}.${LastName}@gmail.com
    VerifyField                 Email                       ${Email}

    # as an example, let's check Phone number format. Should be "+" and 14 numbers
    ${phone_num}=               GetFieldValue               Phone
    Should Match Regexp         ${phone_num}                ^[+]\\d{14}$
    ${LeadId}                   get record id from url
    Set Suite Variable          ${LeadId}
    # GoToRecord                ${LeadId}

    # just an example of using DateTime Library, let's just log today's date on the Log
    # ${date} =                 Get Current Date
    # Log                       Test run on: ${date}


    #                           DeleteRecord                Lead                        ${LeadId}

Converting Lead EMEA
    [Documentation]             HON Lead conversion
    [Tags]                      Lead                        Regression
    JwtAuthenticate             ${jwt_client_id}            ${username}                 ${private_key}              sandbox=true
    JwtLoginAs                  arvi.vaananen@happy-or-not.com.fullcopy
    GoToRecord                  ${LeadId}
    VerifyText                  Convert To Oppo

    #Conver to Oppo flow

    ClickText                   Convert To Oppo
    VerifyText                  Does an Contact exist already for this Lead?
    ClickText                   Next
    VerifyText                  Does an Account exist already for this Lead?
    PickList                    *Main Industry              Other
    Picklist                    Sector                      Other
    Picklist                    *HON Account Size (Override)                            Medium
    ClickText                   Next

    VerifyText                  You are about to convert a Lead to an Opportunity.
    TypeText                    *Nr of Months               12
    ${CloseDate}                Get Current Date            increment=15 days           result_format=%d.%m.%Y
    TypeText                    Estimated Close Date        ${CloseDate}\t
    ${StartDate}                Get Current Date            increment=30 days           result_format=%d.%m.%Y

    #Double click to select existing value filled by setting Close Date
    ClickText                   Service Start Date          doubleclick=True
    TypeText                    Service Start Date          ${StartDate}\t

    ClickText                   Mutual Interest             anchor=Stage
    ClickText                   Mutual Interest             anchor=Measurement Type
    ClickText                   New Rollout                 anchor=Service Type
    ClickText                   New Rollout                 anchor=Back
    ClickText                   Convert
    VerifyText                  Lead successfully updated
    ClickText                   Updating Lead before Conversion
    VerifyText                  Lead converted successfully
    ClickText                   Converting Lead
    VerifyText                  Opportunity updated successfully
    ClickText                   Updating Opportunity after Conversion
    VerifyText                  Account updated successfully
    ClickText                   Updating Account after Conversion
    ClickText                   Done

    VerifyText                  Related List Quick Links
    ${OppoId}                   get record id from url
    Set Suite Variable          ${OppoId}
    #Checks on Created Opportunity
    VerifyStage                 Mutual Interest
    VerifyStageColor            Mutual Interest             navy
    VerifyField                 Opportunity Name            ${Company}                  partial_match=True
    VerifyField                 Opportunity Record Type     General - New Business      partial_match=True
    VerifyField                 Opportunity Currency        EUR - Euro                  partial_match=True
    #Saving date variables to display format for comparison
    ${CloseDateVerify}          Convert Date                ${CloseDate}                date_format=%d.%m.%Y        result_format=%d.%m.%Y
    ScrollTo                    Close Date                  anchor=2
    VerifyField                 Close Date                  ${CloseDateVerify}          partial_match=True
    ${StartDateVerify}          Convert Date                ${StartDate}                date_format=%d.%m.%Y        result_format=%d.%m.%Y
    ScrollTo                    Service Start Date
    VerifyField                 Service Start Date          ${StartDateVerify}          partial_match=True
    ClickText                   All Data
    VerifyText                  Opportunity Information
    #Price Book validation - Could be changed to dynamic
    ScrollTo                    Price Book                  anchor=3
    VerifyField                 Price Book                  STANDARD-EUR                tag=a                       partial_match=True


    ClickFieldValue             Account Name
    ${AccountId}                get record id from url
    ClickText                   Edit
    UseModal                    On


    ClickFieldValue             VAT Number (EU)
    UseModal                    Off
    TypeText                    FI12345678                  FI22603021
    ClickText                   Validate
    ClickText                   Save
    TypeText                    Legal Street                Viistokatu 1
    TypeText                    Legal City                  Tampere
    TypeText                    Legal Zip/Postal Code       33100
    ClickText                   Save                        partial_match=False
    JwtLoginAs                  anna.levaniemi@happy-or-not.com.fullcopy
    GoToRecord                  ${AccountId}
    ClickText                   All Data
    ClickText                   Edit
    UseModal                    On
    PickList                    ERP Integration Status      In Sync
    ClickText                   Save                        partial_match=False
    UseModal                    Off

Edit Opportunity EMEA
    [Documentation]             HON Opportunity Edit
    [Tags]                      Opportunity
    # Add selection of opportunity ID to previous test and add here and validate
    JwtLoginAs                  arvi.vaananen@happy-or-not.com.fullcopy
    GoToRecord                  ${OppoId}
    VerifyText                  Related List Quick Links

    ClickText                   Edit
    UseModal                    On
    TypeText                    Forecast ARR                15000
    ClickText                   Select a date for Close Date                            anchor=Ready for Renewal
    TypeText                    Description                 Here should be original customer message from Lea
    TypeText                    \#Nr of Smiley Device Subscriptions                     4                           anchor=Numbers
    ClickText                   Save                        partial_match=False
    UseModal                    Off

    #Verifying edits
    VerifyText                  Related List Quick Links
    ScrollTo                    Forecast ARR
    VerifyField                 Forecast ARR                EUR 15 000,00
    ScrollTo                    \#Nr of Smiley Device Subscriptions
    VerifyField                 \#Nr of Smiley Device Subscriptions                     4                           partial_match=True

    VerifyText                  ${Company}

    ClickText                   All Data
    VerifyText                  Opportunity Information

    ScrollTo                    Price Book                  anchor=Inclusive ACV
    ClickText                   Edit Price Book
    ClickText                   Clear Price Book Selection
    ComboBox                    Search Price Books...       STANDARD-EUR
    ClickText                   Save


Create Quote for Existing Opportunity EMEA
    [Documentation]             Create Quote (Standard)
    [Tags]                      Quote(Standard)

    #Create Quote
    GoToRecord                  ${OppoId}
    VerifyText                  Related List Quick Links

    ClickText                   Create Quote
    UseModal                    On
    VerifyText                  Select Delivery Option
    ClickText                   One shipping address for all items
    ClickText                   Continue
    VerifyText                  Selected Products
    ClickText                   Add Product
    UseModal                    Off

    #Main Product Selection Screen
    VerifyText                  Select Product Type
    #Modal picked from UI element (inspect)
    UseModal                    On                          //lightning-modal
    ClickText                   Main Product
    ClickText                   Next

    VerifyText                  Select Main Product
    Click Text                  Smiley Digital
    ClickText                   Next                        partial_match=False

    VerifyText                  Selected: Smiley Digital
    ClickText                   Add                         partial_match=False
    UseModal                    Off

    #Back in Edit lines Main view
    VerifyText                  Selected Products

    VerifyText                  WEB-SMILEY-DIGITAL
    VerifyText                  SMILEY-DIGITAL-SETUP-FEE
    VerifyText                  WEB-SMILEY-SUB-LIST


    #ClickText                  Add Product
    #VerifyText                 Select Subproduct
    #VerifyText                 Smiley Touch Pipe Leg
    #ClickText                  Smiley Touch Pipe Leg
    #ClickText                  Next                        partial_match=False
    # VerifyText                Select Subproducts
    # ClickText                 Add                         partial_match=False
    # VerifyText                Create Quote
    # VerifyText                Selected Products
    ClickText                   Save Quote

    #Edit Quote and Sync it to Opportunity


    VerifyText                  Quote (Standard)
    VerifyField                 Status                      Draft                       partial_match=True
    ClickText                   Submit for Approval
    #Validate country and checkquote without approval requirement

    VerifyText                  Quote Approved
    ClickText                   Finish
    VerifyField                 Approval Status             Approved                    partial_match=True
    ClickText                   Start Sync
    UseModal                    On
    VerifyText                  Sync Quote (Standard)
    ClickText                   Continue
    UseModal                    Off
    VerifyField                 Syncing                     Syncing                     partial_match=True
    ClickText                   Document Generator
    UseModal                    On
    ClickText                   Select a template           anchor=Template
    ClickText                   HON EMEA Order Form (HON_EMEAOrderFormPDF)
    ClickText                   Generate                    anchor=2
    UseModal                    Off

    #UseModal                   On
    ClickText                   Related
    VerifyText                  Quote Line Items
    ScrollTo                    Notes & Attachments
    ${Visible}                  IsText                      Quote Documents(1)          timeout=3
    IF                          not ${Visible}
        RefreshPage
        ClickText               Related
        VerifyText              Quote Line Items
        ScrollTo                Notes & Attachments
        VerifyText              Quote Documents(1)
    END
    # Not finding related list every time?
    ScrollTo                    HON_EMEAOrderFormPDF
    ClickText                   HON_EMEAOrderFormPDF        anchor=Document Name
    VerifyText                  HON_EMEAOrderFormPDF
    ClickFieldValue             Quote
    ClickText                   Related
    VerifyText                  Notes & Attachments
    ScrollTo                    HON_EMEAOrderFormPDF
    ClickItem                   HON_EMEAOrderFormPDF        anchor=Notes & Attachments
    VerifyText                  HON_EMEAOrderFormPDF

    # Set Library Search Order                              QVision                     QForce
    # #Open Downloads
    # HotKey                    ctrl                        j
    # VerifyText                Recent download history
    # ClickText                 .pdf                        anchor=Recent download history
    # ClickText                 100%
    # WriteText                 150\n
    # VerifyText                Exhibit A - Order Form
    # VerifyRow                 Date:                       Dec-3-2026
    # ClickText                 Address details
    # #HotKey                   pagedown
    # FOR                       ${i}                        IN RANGE                    10
    #                           ${visible}=                 IsText                      MASTER SUBSCRIPTION AGREEMENT
    #                           IF                          ${visible}
    #                           Exit For Loop
    #                           ELSE
    #                           # HotKey                    Down
    #                           HotKey                      pagedown
    #                           END
    # END
    # VerifyTableCell           Smiley Digital Setup Fee    Quantity                    1                           below=10                    above=10    left=5    right=5
    # VerifyTableCell           Smiley Digital Setup Fee    Start                       1/2/2027                    table_caption=Products and Services:
    # VerifyTableCell           Smiley Digital Subscription                             Order                       12                          table_caption=Products and Services:    left=5    right=5
    # #HotKey                   Down
    # Set Library Search Order                              QForce                      QVision
    # CloseOthers

    # Use PDF, how to find correct file to validate
    ${PdfName}                  GetText                     HON_EMEAOrderFormPDF
    Log To Console              ${PdfName}
    ClickText                   Download
    #Added pause here to wait for download to be ready
    Wait Until Keyword Succeeds                             30s                         2s                          UsePdf                      ${PdfName}
    ${PdfText}                  GetPdfText
    Log To Console              ${PdfText}
    VerifyPdfText               Exhibit A
    #Picking Table from PDF to separate variable
    ${TableText}                GetPdfText                  between=Products and Services???Recurring Annual Total
    Log To Console              ${TableText}
    #Saving rows as a list
    @{RowText}                  Split String                ${TableText}                Smiley
    Log To Console              ${RowText}[0]
    #Checking header row from table
    Should Contain              ${RowText}[0]               Product
    Should Contain              ${RowText}[0]               Quantity
    Should Contain              ${RowText}[0]               Start Date
    Should Contain              ${RowText}[0]               End Date
    Should Contain              ${RowText}[0]               OrderTerm
    Should Contain              ${RowText}[0]               Type
    # Should Contain            ${RowText}[0]               Annual/Unit Price
    Should Contain              ${RowText}[0]               Total Price

    #1st Product row from pdf table
    Log To Console              ${RowText}[1]
    Should Contain              ${RowText}[1]               Digital Setup Fee
    #Finding original Opportunity start date from document
    Should Contain              ${RowText}[1]               ${StartDateVerify}

    #2nd Product row
    Log To Console              ${RowText}[2]
    Should Contain              ${RowText}[2]               Digital Subscription
    Should Contain              ${RowText}[2]               ${StartDateVerify}

    ClickText                   Close
    #UseModal                   Off


    ClickText                   Details
    ClickText                   Sent to Customer            anchor=Pending Signature
    ClickText                   Mark as Current Status
    ClickText                   Sent to Customer            anchor=Pending Signature
    VerifyField                 Status                      Sent to Customer            partial_match=True
    ${QuoteName}                GetFieldValue               Quote (Standard) Name
    ${QuoteArr}                 GetFieldValue               ARR
    ${QuoteId}                  get record id from url
    ClickFieldValue             Opportunity Name
    ScrollTo                    Quick Pricing & Numbers
    VerifyField                 ARR                         ${QuoteArr}                 partial_match=True
    #ClickText                  Quotes (Standard)

    GoToRecord                  ${QuoteId}


    ClickText                   Signed                      anchor=Pending Signature
    # ClickText                 Dismiss notification        anchor=Mark as Current Status
    ClickText                   Mark as Current Status
    VerifyText                  successful


    ClickFieldValue             Opportunity Name
    VerifyText                  Guidance for Success
    ClickText                   Related                     anchor=Details
    ScrollTo                    Orders                      anchor=2
    VerifyText                  Orders(1)
    UseTable                    Order Number
    ClickCell                   r2/c?Order Number           tag=a


    VerifyField                 Order Start Date            ${StartDateVerify}          partial_match=True
    ${OrderId}                  get record id from url
    JwtLoginAs                  anna.levaniemi@happy-or-not.com.fullcopy
    GoToRecord                  ${OrderId}

    VerifyField                 Order Start Date            ${StartDateVerify}          partial_match=True
    VerifyField                 Activation Status           Draft                       partial_match=True
    ${OrderNumber}              GetFieldValue               Order Number
    ${OrderTotal}               GetFieldValue               Order Amount
    ClickText                   Edit
    UseModal                    On
    PickList                    *Activation Status          Activated
    # ClickCheckbox             TRIGGER - Create Delivery                               on
    ClickText                   Save                        partial_match=False
    UseModal                    Off
    ClickText                   Related
    ClickText                   Details
    ClickFieldValue             Contract Number
    VerifyField                 Activation Status           Activated                   partial_match=True
    ClickFieldValue             Order
    ClickText                   Edit
    UseModal                    On
    VerifyText                  Bill Now
    ScrollTo                    Bill Now                    anchor=PO Number
    ClickCheckbox               Bill Now                    On                          anchor=PO Number
    ClickText                   Save                        partial_match=False
    UseModal                    Off
    # VerifyText                Order ${OrderNumber} was saved.

    ClickText                   Related                     anchor=Details
    ScrollTo                    Invoices                    anchor=2
    ClickText                   12011
    SwitchWindow                NEW
    VerifyField                 Status                      Draft                       partial_match=True
    VerifyField                 Subtotal                    ${OrderTotal}               partial_match=True
    ClickText                   Edit                        partial_match=False
    UseModal                    On
    VerifyField                 Subtotal                    ${OrderTotal}               partial_match=True
    VerifyPickList              Status                      Posted
    PickList                    Status                      Posted
    ClickText                   Save                        partial_match=False
    VerifyField                 ERP Integration Status      Fresh


    #Table Looping Example
    # UseTable                  Quote (Standard) Number
    # VerifyTable               r2/c?Quote (Standard) Name                              ${QuoteName}
    # ClickCell                 r2/c?Quote (Standard) Name                              tag=a
    # UseTable                  Sales Price
    # ${Rows}                   GetTableRow                 //last
    # FOR                       ${i}                        IN RANGE                    2                           ${Rows+1}
    #                           ClickCell                   r${i}/c?Product             tag=a
    #                           Sleep                       1
    #                           Back
    #                           VerifyText                  Quote Line Items
    # END
    #VerifyText                 ${QuoteName}

    #Table Example
    # UseTable                  Quote (Standard) Name
    # ClickCell                 r2/c2
