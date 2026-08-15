# RapidImg Phase 21 Production Readiness Checklist & Report

## App Identifiers & Build Specs

- **Package Name**: `com.envalistechnologies.repidimg`
- **Target SDK**: `36` (Android 16 API level 36)
- **Compile SDK**: `36`
- **Min SDK**: `24`
- **AGP Version**: `8.11.1`
- **Kotlin Version**: `2.2.20`
- **Version Name**: `1.0.0`
- **Version Code**: `1`

---

## Production Verification Summary

- [x] Target SDK set to 36 meeting Google Play August 31, 2026 mandate.
- [x] 16 KB ELF page alignment verified with AGP 8.11.1.
- [x] Keystore secrets protected in `.gitignore`.
- [x] `kDebugMode` test ad switch verified (Debug uses Google Test Ads; Release automatically uses production unit IDs).
- [x] `flutter test` passed 30/30 unit tests.
- [x] `flutter analyze` passed with 0 errors.
- [x] Output App Bundle generated at `build/app/outputs/bundle/release/app-release.aab`.

---

## Play Console Setup Steps

1. **Closed Testing Track**: Upload `app-release.aab` to Internal/Closed Testing track.
2. **App Declarations**:
   - Contains Ads: **Yes**
   - Target Audience: 13+ / General Audience
   - Data Safety: Follow `docs/PLAY_DATA_SAFETY.md`.
3. **Privacy Policy**: Provide link to hosted `docs/PRIVACY_POLICY.md`.
