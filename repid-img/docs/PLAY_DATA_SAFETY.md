# Google Play Data Safety Declaration Guide for RapidImg

When filling out the **Data Safety Section** in Google Play Console, use the following verified details based on RapidImg's architecture and third-party SDKs (`google_mobile_ads`):

---

## Overview Declarations

- **Does your app collect or share any of the required user data types?**: Yes (via Google AdMob SDK)
- **Is all of the user data collected by your app encrypted in transit?**: Yes (AdMob uses HTTPS)
- **Do you provide a way for users to request that their data be deleted?**: No account system required; users can reset Advertising ID in Android Settings.

---

## Specific Data Type Declarations

### 1. Device or Other IDs
- **Data Type**: Device or other IDs (e.g. Advertising ID / GAID)
- **Collected**: Yes
- **Shared**: Yes (shared with Google AdMob)
- **Purpose**: Advertising & Marketing, Analytics, App Functionality
- **Optional or Required**: Required for ad delivery

### 2. Location (Coarse Location)
- **Data Type**: Approximate location (derived from IP address by AdMob)
- **Collected**: Yes (by AdMob)
- **Shared**: Yes (shared with Google AdMob)
- **Purpose**: Advertising & Marketing
- **Optional or Required**: Required for geo-relevant ad delivery

---

## Photos & Media Declaration

- **Photos & Videos**: **NOT collected or transmitted**. Photos selected by users remain 100% on the device for editing, compression, and conversion.
