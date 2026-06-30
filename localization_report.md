# Localization Extraction Report

_Generated for **nowdelivery_vendor_app** — 111 unique keys, 134 occurrences across 46 files._

## 1. Summary

- **Unique localization keys:** 111
- **Total string occurrences (incl. duplicates):** 134
- **Files to be modified:** 46
- **Strings excluded (not localized):** 33 entries / patterns
- **Locales:** English values extracted to `app_en.arb` (Arabic `app_ar.arb` to be translated)

## 2. Duplicate strings (one key reused across multiple locations)

| Key | Value | Occurrences |
|-----|-------|-------------|
| `commonEmailAddressLabel` | Email Address | `login_screen.dart:94`<br>`suggestions_form.dart:47`<br>`forgot_password_email_section.dart:21` |
| `commonEnterEmailHint` | Enter Your Email Address Here | `login_screen.dart:96`<br>`suggestions_form.dart:48`<br>`forgot_password_email_section.dart:23` |
| `commonPasswordRequired` | Password is required | `login_screen.dart:116`<br>`create_password_form.dart:43`<br>`create_password_form.dart:72` |
| `suggestionsTitle` | Suggestions & Complaints | `more_menu_list.dart:31`<br>`suggestions_screen.dart:20`<br>`suggestions_form.dart:57` |
| `commonPasswordLabel` | Password | `login_screen.dart:113`<br>`create_password_form.dart:40` |
| `commonEnterPasswordHint` | Enter Your Password Here | `login_screen.dart:121`<br>`create_password_form.dart:51` |
| `commonEmailRequired` | Email is required | `login_screen.dart:100`<br>`forgot_password_screen.dart:83` |
| `commonInvalidEmail` | Please enter a valid email | `login_screen.dart:104`<br>`forgot_password_screen.dart:87` |
| `commonPasswordMinLength` | Password must be at least 6 length | `create_password_form.dart:45`<br>`create_password_form.dart:74` |
| `commonConfirm` | Confirm | `create_new_password_screen.dart:114`<br>`verification_screen.dart:182` |
| `commonOrderDetails` | Order Details | `common_appbar_with_back.dart:12`<br>`order_details_button.dart:32` |
| `commonMore` | More | `nav_bar.dart:46`<br>`more_screen.dart:14` |
| `languageTitle` | Language | `more_menu_list.dart:45`<br>`language_bottom_sheet.dart:45` |
| `helpCenterTitle` | Help Center | `more_menu_list.dart:38`<br>`help_center_screen.dart:23` |
| `helpSupportTicketsTitle` | Support Tickets | `help_center_screen.dart:35`<br>`support_tickets_screen.dart:23` |
| `privacyPolicyTitle` | Privacy Policy | `help_center_screen.dart:48`<br>`help_center_screen.dart:55` |
| `termsConditionsTitle` | Terms & Conditions | `help_center_screen.dart:66`<br>`help_center_screen.dart:73` |
| `ticketNumber` | Ticket Number {number}# | `support_ticket_card.dart:36`<br>`support_tickets_screen.dart:35` |
| `orderWaitingCourier` | Waiting for the courier to arrive... | `action_bar.dart:39`<br>`in_preparation_order_card.dart:43` |

## 3. All extracted strings by feature

### common

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `commonEmailAddressLabel` | Email Address | lib/features/auth/presentation/pages/login_screen.dart:94<br>lib/features/home/presentation/more/suggestions/components/suggestions_form.dart:47<br>lib/features/auth/presentation/widgets/forgot_password_email_section.dart:21 | forgot_password_email_section uses 'Email address' (lower-case a) — normalized to 'Email Address'. |
| `commonEnterEmailHint` | Enter Your Email Address Here | lib/features/auth/presentation/pages/login_screen.dart:96<br>lib/features/home/presentation/more/suggestions/components/suggestions_form.dart:48<br>lib/features/auth/presentation/widgets/forgot_password_email_section.dart:23 |  |
| `commonPasswordLabel` | Password | lib/features/auth/presentation/pages/login_screen.dart:113<br>lib/features/auth/presentation/widgets/create_password_form.dart:40 |  |
| `commonEnterPasswordHint` | Enter Your Password Here | lib/features/auth/presentation/pages/login_screen.dart:121<br>lib/features/auth/presentation/widgets/create_password_form.dart:51 |  |
| `commonEmailRequired` | Email is required | lib/features/auth/presentation/pages/login_screen.dart:100<br>lib/features/auth/presentation/pages/forgot_password_screen.dart:83 |  |
| `commonInvalidEmail` | Please enter a valid email | lib/features/auth/presentation/pages/login_screen.dart:104<br>lib/features/auth/presentation/pages/forgot_password_screen.dart:87 |  |
| `commonPasswordRequired` | Password is required | lib/features/auth/presentation/pages/login_screen.dart:116<br>lib/features/auth/presentation/widgets/create_password_form.dart:43<br>lib/features/auth/presentation/widgets/create_password_form.dart:72 |  |
| `commonPasswordMinLength` | Password must be at least 6 length | lib/features/auth/presentation/widgets/create_password_form.dart:45<br>lib/features/auth/presentation/widgets/create_password_form.dart:74 |  |
| `commonConfirm` | Confirm | lib/features/auth/presentation/pages/create_new_password_screen.dart:114<br>lib/features/auth/presentation/pages/verification_screen.dart:182 |  |
| `commonOrderDetails` | Order Details | lib/core/widgets/common_appbar_with_back.dart:12<br>lib/features/home/presentation/orders/components/order_details_button.dart:32 | In common_appbar_with_back.dart it is a default constructor value; refactor resolves it in build(). |
| `commonMore` | More | lib/core/widgets/nav_bar.dart:46<br>lib/features/home/presentation/more/more_screen.dart:14 |  |

### navigation

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `navOrders` | Orders | lib/core/widgets/nav_bar.dart:36 |  |
| `navProducts` | Products | lib/core/widgets/nav_bar.dart:41 |  |

### auth.login

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `loginTitle` | Log In | lib/features/auth/presentation/widgets/login_header.dart:16 |  |
| `loginSubtitle` | Please Log In To Activate Your Connection Status And Start Receiving Orders. | lib/features/auth/presentation/widgets/login_header.dart:26 | Joined from two adjacent string literals (lines 26-27). |
| `loginForgotPassword` | Forgot Password? | lib/features/auth/presentation/pages/login_screen.dart:144 |  |
| `loginButton` | Log in | lib/features/auth/presentation/pages/login_screen.dart:158 |  |

### auth.forgotPassword

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `forgotPasswordTitle` | Forgot password | lib/features/auth/presentation/pages/forgot_password_screen.dart:64 |  |
| `forgotPasswordSubtitle` | The activation verification will be sent to your email | lib/features/auth/presentation/pages/forgot_password_screen.dart:70 |  |
| `forgotPasswordRequestOtp` | Request OTP | lib/features/auth/presentation/pages/forgot_password_screen.dart:95 |  |

### auth.verification

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `verificationTitle` | Verification Code | lib/features/auth/presentation/pages/verification_screen.dart:131 |  |
| `verificationCodeSentTo` | A 5-Digit Code Has Been Sent To Your Email\n({email}),  | lib/features/auth/presentation/pages/verification_screen.dart:146 | Original embedded a mock address '(Ahmed.Hossam@Now-Delivery.Com)'; converted to an {email} placeholder. Call site keeps passing the current value. Placeholder(s): email |
| `verificationChangeEmail` | Change\nYour Email | lib/features/auth/presentation/pages/verification_screen.dart:150 |  |
| `verificationResendQuestion` | Didn't receive the code?  | lib/features/auth/presentation/widgets/verification_resend_section.dart:17 |  |
| `verificationResendIn` |  Resend in | lib/features/auth/presentation/widgets/verification_resend_section.dart:44 | Leading space preserved (precedes a countdown value). |
| `verificationPasteCode` | Paste Code | lib/features/auth/presentation/widgets/verification_paste_code_chip.dart:34 |  |

### auth.createPassword

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `createPasswordTitle` | Create A New Password | lib/features/auth/presentation/pages/create_new_password_screen.dart:95 |  |
| `createPasswordSubtitle` | Please Add A Strong Password To Protect Your\nData | lib/features/auth/presentation/pages/create_new_password_screen.dart:96 |  |
| `passwordLabelConfirm` | Confirm Password | lib/features/auth/presentation/widgets/create_password_form.dart:69 |  |
| `passwordHintConfirm` | Enter Your Confirm Password Here | lib/features/auth/presentation/widgets/create_password_form.dart:83 |  |
| `passwordMismatch` | confirm Password is not match password | lib/features/auth/presentation/widgets/create_password_form.dart:77 |  |
| `passwordRuleNumber` | Must Contain At Least One Number | lib/features/auth/presentation/widgets/create_password_form.dart:105 |  |
| `passwordRuleMinChars` | At Least 8 Characters | lib/features/auth/presentation/widgets/create_password_form.dart:109 |  |
| `passwordRuleMatch` | The Passwords Must Match | lib/features/auth/presentation/widgets/create_password_form.dart:113 |  |
| `passwordRuleCase` | Must Contain Both Uppercase & Lowercase Letters | lib/features/auth/presentation/widgets/create_password_form.dart:117 |  |

### more

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `moreProfileTitle` | Profile | lib/features/home/presentation/more/components/more_menu_list.dart:25 |  |
| `moreProfileSubtitle` | Edit Data - Login And Password | lib/features/home/presentation/more/components/more_menu_list.dart:26 |  |
| `moreSuggestionsSubtitle` | Share Your Ideas & Help Develop The Now Delivery Com... | lib/features/home/presentation/more/components/more_menu_list.dart:32 |  |
| `morePrivacySubtitle` | Privacy Policy - Terms And Conditions | lib/features/home/presentation/more/components/more_menu_list.dart:39 |  |
| `moreLanguageSubtitle` | Control The App Language | lib/features/home/presentation/more/components/more_menu_list.dart:46 |  |
| `moreLogout` | Log Out | lib/features/home/presentation/more/components/more_menu_list.dart:52 |  |
| `moreLogoutSubtitle` | You Will Be Required To Enter Your Login Information Ag... | lib/features/home/presentation/more/components/more_menu_list.dart:53 |  |
| `storeCodeLabel` | Store Code: {code} | lib/features/home/presentation/more/components/store_profile_header.dart:66 | Label localized; the code value stays dynamic. Placeholder(s): code |
| `languageTitle` | Language | lib/features/home/presentation/more/components/more_menu_list.dart:45<br>lib/features/home/presentation/more/components/language_bottom_sheet.dart:45 |  |

### suggestions

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `suggestionsTitle` | Suggestions & Complaints | lib/features/home/presentation/more/components/more_menu_list.dart:31<br>lib/features/home/presentation/more/suggestions/suggestions_screen.dart:20<br>lib/features/home/presentation/more/suggestions/components/suggestions_form.dart:57 |  |
| `suggestionsNameLabel` | Name | lib/features/home/presentation/more/suggestions/components/suggestions_form.dart:27 |  |
| `suggestionsNameHint` | Enter Your Full Name Here | lib/features/home/presentation/more/suggestions/components/suggestions_form.dart:28 |  |
| `suggestionsMobileLabel` | Mobile Number | lib/features/home/presentation/more/suggestions/components/suggestions_form.dart:37 |  |
| `suggestionsMobileHint` | Enter Your Mobile Number Here | lib/features/home/presentation/more/suggestions/components/suggestions_form.dart:38 |  |
| `suggestionsMessageHint` | Write Your Suggestion Or Your Comments Here | lib/features/home/presentation/more/suggestions/components/suggestions_form.dart:58 |  |
| `suggestionsSubmit` | Submitting The Proposal | lib/features/home/presentation/more/suggestions/components/submit_proposal_button.dart:22 |  |

### help

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `helpCenterTitle` | Help Center | lib/features/home/presentation/more/components/more_menu_list.dart:38<br>lib/features/home/presentation/more/help/help_center_screen.dart:23 |  |
| `helpSupportTicketsTitle` | Support Tickets | lib/features/home/presentation/more/help/help_center_screen.dart:35<br>lib/features/home/presentation/more/help/support_tickets_screen.dart:23 |  |
| `helpSupportTicketsDesc` | A Chat Opened By The User To Report A Problem From The Support Team | lib/features/home/presentation/more/help/help_center_screen.dart:37 | Joined from two adjacent literals (lines 37-38). |
| `privacyPolicyTitle` | Privacy Policy | lib/features/home/presentation/more/help/help_center_screen.dart:48<br>lib/features/home/presentation/more/help/help_center_screen.dart:55 |  |
| `privacyPolicyDesc` | The Privacy Of The Information We Collect And The Reasons For Collecting It | lib/features/home/presentation/more/help/help_center_screen.dart:50 | Joined from two adjacent literals (lines 50-51). |
| `termsConditionsTitle` | Terms & Conditions | lib/features/home/presentation/more/help/help_center_screen.dart:66<br>lib/features/home/presentation/more/help/help_center_screen.dart:73 |  |
| `termsConditionsDesc` | Protecting The Rights Of Parties And Providing A Legal Framework | lib/features/home/presentation/more/help/help_center_screen.dart:68 | Joined from two adjacent literals (lines 68-69). |
| `helpHeroTitle` | How Can We Help? | lib/features/home/presentation/more/help/components/help_hero_card.dart:26 |  |
| `helpHeroSubtitle` | Didn't Find The Answer You Were Looking For? Contact Our Support Center! | lib/features/home/presentation/more/help/components/help_hero_card.dart:34 | Joined from two adjacent literals (lines 34-35). |
| `helpWriteMessageHint` | Write Your Message Here.. | lib/features/home/presentation/more/help/components/chat_input_bar.dart:56 |  |
| `ticketCreateNew` | Create New Ticket | lib/features/home/presentation/more/help/support_tickets_screen.dart:43 |  |
| `ticketNew` | New Ticket | lib/features/home/presentation/more/help/support_tickets_screen.dart:48 |  |
| `ticketNumber` | Ticket Number {number}# | lib/features/home/presentation/more/help/components/support_ticket_card.dart:36<br>lib/features/home/presentation/more/help/support_tickets_screen.dart:35 | Placeholder(s): number |

### products

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `productsManagementTitle` | Products Management | lib/features/home/presentation/products/products_screen.dart:14 |  |
| `productsSearchHint` | Searching For A Product.. | lib/features/home/presentation/products/components/product_search_field.dart:101 |  |
| `productAvailable` | Available | lib/features/home/presentation/products/components/availability_toggle.dart:36 |  |
| `productNotAvailable` | Not Available | lib/features/home/presentation/products/components/availability_toggle.dart:27 |  |
| `productsEmptyTitle` | No Product Found | lib/features/home/presentation/products/components/products_list.dart:114 |  |
| `productsEmptyMessage` | Sorry, the word you entered was not found. Please check again or search using a different keyword. | lib/features/home/presentation/products/components/products_list.dart:120 |  |
| `searchResultsOf` | Results Of  | lib/features/home/presentation/products/components/search_results_header.dart:37 | RichText fragment; the highlighted query is a separate dynamic span. |
| `searchResultsFound` | Found | lib/features/home/presentation/products/components/search_results_header.dart:66 | RichText fragment; the count is a separate dynamic span. |

### orders

| Suggested key | English value | Source file(s):line | Notes |
|---------------|---------------|---------------------|-------|
| `ordersTabNew` | New Orders | lib/features/home/presentation/orders/components/orders_tabs.dart:92 |  |
| `ordersTabInPreparation` | In Preparation | lib/features/home/presentation/orders/components/orders_tabs.dart:96 |  |
| `ordersTabLog` | Orders Log | lib/features/home/presentation/orders/components/orders_tabs.dart:101 |  |
| `ordersEmptyNew` | No new orders right now. | lib/features/home/presentation/orders/components/new_orders_tab.dart:50 |  |
| `ordersEmptyInPreparation` | No orders in preparation. | lib/features/home/presentation/orders/components/in_preparation_tab.dart:47 |  |
| `ordersEmptyLog` | No orders logged yet. | lib/features/home/presentation/orders/components/orders_log.dart:14 |  |
| `orderApprove` | Approve | lib/features/home/presentation/orders/components/new_order_card.dart:49 |  |
| `orderReject` | Reject | lib/features/home/presentation/orders/components/new_order_card.dart:60 |  |
| `orderApproval` | Approval | lib/features/home/presentation/orders/components/action_bar.dart:53 |  |
| `orderRejection` | Rejection | lib/features/home/presentation/orders/components/action_bar.dart:64 |  |
| `orderWaitingCourier` | Waiting for the courier to arrive... | lib/features/home/presentation/orders/components/action_bar.dart:39<br>lib/features/home/presentation/orders/components/in_preparation_order_card.dart:43 |  |
| `orderReadyForDeliveryAction` | Ready for delivery | lib/features/home/presentation/orders/components/action_bar.dart:40 |  |
| `orderReadyForDelivery` | Ready For Delivery | lib/features/home/presentation/orders/components/in_preparation_order_card.dart:44 | Distinct casing from 'Ready for delivery' in action_bar.dart; kept separate to preserve exact text. |
| `orderIsReady` | The order is ready, the courier is on the way to pick it up | lib/features/home/presentation/orders/components/order_is_ready.dart:18 |  |
| `orderCountdownLabel` | Time Remaining To Confirm The Order | lib/features/home/presentation/orders/components/order_countdown.dart:55 |  |
| `orderNumberLabel` | Order Number :  | lib/features/home/presentation/orders/components/order_info_section.dart:27 |  |
| `orderLocationLabel` | Location:  | lib/features/home/presentation/orders/components/order_info_section.dart:35 |  |
| `orderTotalLabel` | Total Order: | lib/features/home/presentation/orders/components/order_info_section.dart:40 |  |
| `orderStatusCompleted` | Completed | lib/features/home/presentation/orders/components/order_info_section.dart:113 |  |
| `orderSummaryTitle` | Order Summary | lib/features/home/presentation/orders/order_details_screen.dart:74 |  |
| `orderSummarySubtotal` | Subtotal | lib/features/home/presentation/orders/components/order_summary_card.dart:24 |  |
| `orderSummaryDelivery` | Delivery | lib/features/home/presentation/orders/components/order_summary_card.dart:26 |  |
| `orderSummaryVat` | Total VAT. | lib/features/home/presentation/orders/components/order_summary_card.dart:28 |  |
| `orderSummaryTotal` | Total Order | lib/features/home/presentation/orders/components/order_summary_card.dart:33 |  |
| `orderQuantityLabel` | Quantity: {count} | lib/features/home/presentation/orders/components/order_detail_line_item.dart:63 | Placeholder(s): count |
| `orderCustomerComment` | Customer Comment | lib/features/home/presentation/orders/components/order_activity_section.dart:104 | Default constructor value; refactor resolves it in build(). |
| `orderTracking` | Order Tracking | lib/features/home/presentation/orders/components/order_activity_section.dart:204 | Default constructor value; refactor resolves it in build(). |
| `storeStatusTitle` | Store Status | lib/features/home/presentation/orders/components/store_status_card.dart:32 |  |
| `storeStatusClosed` | Closed | lib/features/home/presentation/orders/components/store_status_card.dart:39 |  |
| `storeStatusActive` | Active | lib/features/home/presentation/orders/components/store_status_card.dart:48 |  |
| `storeClosedTitle` | Your Store Is Currently Closed. | lib/features/home/presentation/orders/components/store_closed_view.dart:27 |  |
| `storeClosedBody` | You Will Not Be Able To Receive Any New Customer Orders While The Store Status Is "Closed." Please Activate The "Store Status" Button At The Top To Start Receiving Orders Immediately. | lib/features/home/presentation/orders/components/store_closed_view.dart:34 | Joined from three adjacent literals (lines 34-36). |
| `requestDeniedTitle` | Request Denied | lib/features/home/presentation/orders/components/request_denied_sheet.dart:62 |  |
| `requestDeniedReasonTitle` | Reason for denial | lib/features/home/presentation/orders/components/request_denied_sheet.dart:74 |  |
| `requestDeniedWarningPrefix` | Warning:  | lib/features/home/presentation/orders/components/request_denied_sheet.dart:119 |  |
| `requestDeniedWarningBody` | Denying Requests Without A Significant Reason Violates The Terms Of Use, And Repeatedly Denying Purchase Requests May Lead To Account Suspension As Well As A Decrease In Store Rating. | lib/features/home/presentation/orders/components/request_denied_sheet.dart:124 | Joined from four adjacent literals (lines 124-127). |
| `requestDeniedReasonHint` | Please Enter Your Reason For Denial Here In Detail.. | lib/features/home/presentation/orders/components/request_denied_sheet.dart:175 |  |
| `requestDeniedReversal` | Reversal | lib/features/home/presentation/orders/components/request_denied_sheet.dart:209 |  |
| `requestDeniedConfirm` | Denial | lib/features/home/presentation/orders/components/request_denied_sheet.dart:240 |  |

## 4. Excluded strings & why (not user-facing / out of scope)

Per requirements 3 & 9: technical constants, route/keys, asset paths, regex, data-model & mock/sample data, dev placeholders, and language endonyms are intentionally skipped.

| File:Line | String | Reason excluded |
|-----------|--------|-----------------|
| `lib/features/auth/presentation/pages/login_screen.dart:22` | bbb@f.com | Dev placeholder — TextEditingController seed text |
| `lib/features/auth/presentation/pages/login_screen.dart:25` | 55555 | Dev placeholder — password controller seed text (numeric) |
| `lib/features/auth/presentation/pages/create_new_password_screen.dart:19` | Basem!11 | Dev placeholder — controller seed text |
| `lib/features/auth/presentation/pages/create_new_password_screen.dart:22` | Basem!11 | Dev placeholder — controller seed text |
| `lib/features/auth/presentation/pages/create_new_password_screen.dart:88` | rebuild ==== pass | Debug print() statement |
| `lib/main.dart:33` | Now Delivery Vendor | App/brand name (MaterialApp.title) |
| `lib/main.dart:59` | Error loading localization: $error | Dev error fallback (only shown if l10n fails to load) |
| `lib/features/home/presentation/more/components/language_provider.dart:5` | العربية | Language endonym — shown in its own script by design, not translated |
| `lib/features/home/presentation/more/components/language_provider.dart:6` | English | Language endonym — shown in its own script by design, not translated |
| `lib/features/home/presentation/orders/order_details_screen.dart:85` | Dunya Khaled | Mock data (CustomerComment sample) |
| `lib/features/home/presentation/orders/order_details_screen.dart:86` | 25/5/2023 | Mock data (sample date) |
| `lib/features/home/presentation/orders/order_details_screen.dart:88` | Honestly, the device is amazing... | Mock data (sample comment) |
| `lib/features/home/presentation/orders/order_details_screen.dart:92` | Step Name | Placeholder mock data (OrderTrackingStep) |
| `lib/features/home/presentation/orders/order_details_screen.dart:93` | Description | Placeholder mock data (OrderTrackingStep) |
| `lib/features/home/presentation/orders/order_details_screen.dart:98` | Step Name | Placeholder mock data (OrderTrackingStep) |
| `lib/features/home/presentation/orders/order_details_screen.dart:99` | Description | Placeholder mock data (OrderTrackingStep) |
| `lib/features/home/presentation/products/components/products_list.dart:35` | Huawei MateBook D 16, Core I5, 16GB, 512GB, 16 Inches, Silver | Mock product data |
| `lib/features/home/presentation/products/components/products_list.dart:39` | Huawei MateBook D 16, Core I5, 16GB, 512GB, 16 Inches, Silver | Mock product data |
| `lib/features/home/presentation/orders/orders_screen.dart:14` | Abdulaziz Al-Asiri | Mock vendor name |
| `lib/features/home/presentation/orders/orders_screen.dart:14` | Extra | Mock store name |
| `lib/features/home/presentation/more/components/more_body.dart:20` | Art & Beauty Store | Mock store profile data |
| `lib/features/home/presentation/more/components/more_body.dart:24` | A Simple Description Of The Store Is An Example Of Text That ... | Mock/placeholder store description |
| `lib/features/home/presentation/orders/components/order_model.dart:*` | (all literals) | Data model + sample order data ('replaced by real orders once the data layer lands') |
| `lib/features/home/presentation/more/help/components/support_ticket_model.dart:*` | (all literals) | Data model + sample ticket message |
| `lib/features/home/presentation/more/help/components/ticket_chat_provider.dart:*` | (all literals) | Provider seeding mock chat messages (sample data) |
| `lib/features/home/presentation/more/help/components/legal_content.dart:*` | (all literals) | Placeholder legal text ('text that can be replaced') — localize once real Privacy/Terms content is provided |
| `lib/core/route/app_routes.dart:*` | route name strings | Route names (requirement 3) |
| `lib/core/constants/app_keys.dart:*` | argument keys | Navigation argument keys (requirement 3) |
| `lib/core/services/local_storage.dart:*` | storage keys | Storage/preference keys (requirement 3) |
| `lib/core/assets/app_icons.dart:*` | asset paths | Asset paths (requirement 3) |
| `lib/features/auth/presentation/pages/login_screen.dart:102` | ^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$ | Regex pattern (email validation) |
| `lib/features/auth/presentation/pages/create_new_password_screen.dart:33` | [A-Z] | Regex pattern |
| `lib/features/auth/presentation/pages/create_new_password_screen.dart:34` | [a-z] | Regex pattern |

## 5. Strings that could not be auto-categorized

None left ambiguous — every detected literal was either mapped to a key (section 3) or explicitly excluded with a reason (section 4). Items needing human judgement were the **legal placeholder text** and **mock data**, both excluded and flagged above.

## 6. Files that will be modified during refactor

- `lib/core/widgets/common_appbar_with_back.dart` — 1 replacement(s)
- `lib/core/widgets/nav_bar.dart` — 3 replacement(s)
- `lib/features/auth/presentation/pages/create_new_password_screen.dart` — 3 replacement(s)
- `lib/features/auth/presentation/pages/forgot_password_screen.dart` — 5 replacement(s)
- `lib/features/auth/presentation/pages/login_screen.dart` — 9 replacement(s)
- `lib/features/auth/presentation/pages/verification_screen.dart` — 4 replacement(s)
- `lib/features/auth/presentation/widgets/create_password_form.dart` — 13 replacement(s)
- `lib/features/auth/presentation/widgets/forgot_password_email_section.dart` — 2 replacement(s)
- `lib/features/auth/presentation/widgets/login_header.dart` — 2 replacement(s)
- `lib/features/auth/presentation/widgets/verification_paste_code_chip.dart` — 1 replacement(s)
- `lib/features/auth/presentation/widgets/verification_resend_section.dart` — 2 replacement(s)
- `lib/features/home/presentation/more/components/language_bottom_sheet.dart` — 1 replacement(s)
- `lib/features/home/presentation/more/components/more_menu_list.dart` — 10 replacement(s)
- `lib/features/home/presentation/more/components/store_profile_header.dart` — 1 replacement(s)
- `lib/features/home/presentation/more/help/components/chat_input_bar.dart` — 1 replacement(s)
- `lib/features/home/presentation/more/help/components/help_hero_card.dart` — 2 replacement(s)
- `lib/features/home/presentation/more/help/components/support_ticket_card.dart` — 1 replacement(s)
- `lib/features/home/presentation/more/help/help_center_screen.dart` — 9 replacement(s)
- `lib/features/home/presentation/more/help/support_tickets_screen.dart` — 4 replacement(s)
- `lib/features/home/presentation/more/more_screen.dart` — 1 replacement(s)
- `lib/features/home/presentation/more/suggestions/components/submit_proposal_button.dart` — 1 replacement(s)
- `lib/features/home/presentation/more/suggestions/components/suggestions_form.dart` — 8 replacement(s)
- `lib/features/home/presentation/more/suggestions/suggestions_screen.dart` — 1 replacement(s)
- `lib/features/home/presentation/orders/components/action_bar.dart` — 4 replacement(s)
- `lib/features/home/presentation/orders/components/in_preparation_order_card.dart` — 2 replacement(s)
- `lib/features/home/presentation/orders/components/in_preparation_tab.dart` — 1 replacement(s)
- `lib/features/home/presentation/orders/components/new_order_card.dart` — 2 replacement(s)
- `lib/features/home/presentation/orders/components/new_orders_tab.dart` — 1 replacement(s)
- `lib/features/home/presentation/orders/components/order_activity_section.dart` — 2 replacement(s)
- `lib/features/home/presentation/orders/components/order_countdown.dart` — 1 replacement(s)
- `lib/features/home/presentation/orders/components/order_detail_line_item.dart` — 1 replacement(s)
- `lib/features/home/presentation/orders/components/order_details_button.dart` — 1 replacement(s)
- `lib/features/home/presentation/orders/components/order_info_section.dart` — 4 replacement(s)
- `lib/features/home/presentation/orders/components/order_is_ready.dart` — 1 replacement(s)
- `lib/features/home/presentation/orders/components/order_summary_card.dart` — 4 replacement(s)
- `lib/features/home/presentation/orders/components/orders_log.dart` — 1 replacement(s)
- `lib/features/home/presentation/orders/components/orders_tabs.dart` — 3 replacement(s)
- `lib/features/home/presentation/orders/components/request_denied_sheet.dart` — 7 replacement(s)
- `lib/features/home/presentation/orders/components/store_closed_view.dart` — 2 replacement(s)
- `lib/features/home/presentation/orders/components/store_status_card.dart` — 3 replacement(s)
- `lib/features/home/presentation/orders/order_details_screen.dart` — 1 replacement(s)
- `lib/features/home/presentation/products/components/availability_toggle.dart` — 2 replacement(s)
- `lib/features/home/presentation/products/components/product_search_field.dart` — 1 replacement(s)
- `lib/features/home/presentation/products/components/products_list.dart` — 2 replacement(s)
- `lib/features/home/presentation/products/components/search_results_header.dart` — 2 replacement(s)
- `lib/features/home/presentation/products/products_screen.dart` — 1 replacement(s)
