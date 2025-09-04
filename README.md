# papaBubaApp

iOS app (UIKit + Storyboard + MVVM) with Firebase Auth (Apple/Google).

## Setup
1. `pod install`
2. Open `papaBubaApp.xcworkspace`
3. In `APIClient.swift` setup debugFlag = true if server `https://api.court360.ai/rpc/client` doesnt work.

## Run
- Build & run the `papaBubaApp` scheme.

## Notes
- Access token stored in Keychain; profile in UserDefaults.
- Backend endpoint: `https://api.court360.ai/rpc/client`
