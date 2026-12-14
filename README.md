# FreeChat iOS starter

A Discord-inspired SwiftUI starter app. It includes:
- Server rail and server creation
- Text channels and channel creation
- Local chat timeline and message composer
- Editable display name
- Dark interface
- Local persistence between launches

## Important scope note

This version is a **local prototype**. Messages and servers are saved on the current iPhone only. It does not yet provide cross-device accounts, internet messaging, voice calls, push notifications, or public server discovery. Those require a hosted backend and additional setup. “Free” hosting usually has usage limits; no provider can promise unlimited free service.

## Open and run

1. On a Mac, install Xcode from the Mac App Store.
2. Open `FreeChat.xcodeproj`.
3. In the project settings, choose a unique Bundle Identifier (for example `com.example.freechat`).
4. Select an iPhone simulator or a connected iPhone and press Run.
5. To install on a physical iPhone, configure signing under **Signing & Capabilities** with your Apple account.

## Creating an unsigned IPA with GitHub Actions

This project includes `.github/workflows/build-unsigned-ipa.yml`. It builds the iPhone app on a GitHub-hosted Mac runner and packages an **unsigned** IPA. I cannot run that hosted build from this chat, so this ZIP is still source code plus the build workflow—not an IPA yet.

1. Create a GitHub repository and upload the contents of this folder (including the hidden `.github` folder).
2. Open the repository's **Actions** tab.
3. Select **Build unsigned iOS IPA**, then choose **Run workflow**.
4. When it finishes, open the run and download the `FreeChat-unsigned-IPA` artifact.
5. The downloaded artifact contains `FreeChat-unsigned.ipa`, which you can then sign with a compatible signing tool and your own Apple credentials.

An unsigned IPA is not installable until it is signed with a valid certificate and provisioning profile. A GitHub account is required for this workflow; GitHub's runner availability and usage limits may change.

## Project layout

- `FreeChat/FreeChatApp.swift` — app entry point
- `FreeChat/ChatModels.swift` — models and local persistence
- `FreeChat/ContentView.swift` — interface and interactions

## Next step for online chat

To turn this into a real multi-user community app, add authentication, a database, realtime message delivery, membership permissions, moderation/reporting, and push notifications. A hosted backend may offer a free tier, but usage limits and terms can change.
