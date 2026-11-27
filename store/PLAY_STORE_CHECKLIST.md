# Play Store release checklist — NewsFlutt(English)

## Release artifacts (built 2026-11-26)

- **Upload bundle:** `release/NewsFlutt-English-1.0.0+1.aab`
- **Application ID:** `com.newsflutt.english` (permanent after first upload)
- **Upload key:** `newsflutt-english-upload.jks` (project root), alias `upload`,
  SHA-256 `D5:38:6B:11:57:B9:38:94:A5:35:77:8F:7C:E8:54:35:66:69:CC:59:39:A8:05:49:BD:5E:A7:D0:E8:EA:3E:B6`
- **Passwords:** `android/key.properties`
- Listing text: `store/LISTING.md` · graphics: `store/` · policy page: `store/privacy-policy/privacy-policy.html`

## Before uploading

1. Back up `newsflutt-english-upload.jks` + `android/key.properties` outside
   this folder (both are git-ignored). This key is separate from the Bangla app's.
2. Host `store/privacy-policy/privacy-policy.html` (e.g. next to the Bangla one,
   `…/newsflutt-english/privacy-policy.html`) and use that URL.
3. Play Console → create a **new app** "NewsFlutt(English)" → upload the `.aab`.
4. For every later upload, bump `version:` in `pubspec.yaml` (e.g. `1.0.1+2`).

## Play Console answers (same as the Bangla app)

- Data safety → **No data collected or shared**; encrypted in transit → **Yes**
- Ads → **No**
- News & magazine declaration → entity **Yes (FLUTTBIZ IT SOLUTIONS)**,
  category **Commercial / private**, aggregator **Yes**
- Permissions: INTERNET, POST_NOTIFICATIONS (runtime), WorkManager internals
  (WAKE_LOCK, ACCESS_NETWORK_STATE, RECEIVE_BOOT_COMPLETED, shortService FGS)
