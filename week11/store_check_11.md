# Week 11 — Store pre-review

Store: AppGallery  
Version tested: 1.0.0 — installed version requires confirmation  
Phone: Samsung — sumsung s24 ultra

## A. The checklist

| # | Item | Result | Note |
|---|---|---|---|
| 1 | Launch and completeness | problem | Weather and outfit loading problems were identified in the store review; code fixes are awaiting a new build. |
| 2 | Review account (Demo, console) | problem | Demo login has been implemented in the updated source code but requires verification in the store build. |
| 3 | Account deletion | problem | Account deletion has been implemented in Settings but requires verification in the store build. |
| 4 | Privacy policy (store page and app) | problem | The privacy policy has been updated, but the store listing and installed version require verification. |
| 5 | Data sent to AI (disclosure and permission) | problem | AI consent has been implemented in the updated source code. |
| 6 | Reporting AI content | problem | Chatbot content reporting has been implemented but requires verification in the store build. |
| 7 | Privacy forms | | AppGallery privacy declarations require verification. |
| 8 | Store page (and Turkey) | problem | The store review identified discrepancies between the application and its listing. |
| 9 | Permissions | | Installed application permissions require verification. |
| 10 | Technical condition | n/a | The listed technical conditions concern Google Play and Galaxy Store rather than AppGallery. |

## B. The critical reviewer

### B.1 What I asked

Review Weatherly for potential AppGallery rejection risks and identify the three strongest reasons.

### B.2 The assistant's three reasons, word for word

1. **Privacy and personal data:** Weatherly processes email addresses, location information and chatbot messages. AppGallery could reject the application if its privacy policy, consent mechanisms or store privacy declarations do not accurately describe this processing.

2. **AI-generated content:** Weatherly uses an external AI service to generate chatbot responses. Inadequate content moderation, missing AI-generated content identifiers or insufficient reporting mechanisms could result in rejection.

3. **Application functionality:** Weatherly depends on external weather services and a hosted backend. If the reviewer cannot log in or load the weather and outfit recommendations reliably, the application could be rejected for incomplete functionality.

### B.3 My checks

| Reason | The guideline page I read (link) | What I found |
|---|---|---|
| 1 | https://developer.huawei.com/consumer/en/doc/app/50104-07 | Personal guideline verification pending. |
| 2 | https://developer.huawei.com/consumer/en/doc/app/50104-04 | Personal guideline verification pending. |
| 3 | https://developer.huawei.com/consumer/en/doc/app/50104-03 | Personal guideline verification pending. |

Answered: Reason 3 has been addressed in the source code through weather caching, backup weather services and improved error handling.

Wrong: No objection has yet been demonstrated to be incorrect with evidence.

## C. The host

| Part | Host | Plan | Ends on | Where I read it (link) | Checked on |
|---|---|---|---|---|---|
| Server | Render | Free | Verification pending | https://dashboard.render.com/ | |
| Database | Upstash Redis | Free | Verification pending | https://console.upstash.com/ | |

Data after a restart: Verification pending. Persistent Redis storage has been implemented.

## D. Decisions (by Saturday)

| Finding | Source | Decision | New version / issue, or why not |
|---|---|---|---|
| Privacy disclosure and consent | B2.1 | not fixed | Code changes completed; submission of version 1.1.0 (3) is pending. |
| AI content moderation and reporting | B2.2 | not fixed | Moderation, AI content labels and reporting implemented; new build submission pending. |
| Weather and outfit functionality | B2.3 | not fixed | Weather caching and backup provider implemented; new build submission pending. |
| Demo login | A2 | not fixed | Demo login implemented; new build submission pending. |
| Account deletion | A3 | not fixed | Account deletion implemented; new build submission pending. |
| Store listing discrepancies | A8 | not fixed | Application name and icon updated in source code; store listing verification pending. |