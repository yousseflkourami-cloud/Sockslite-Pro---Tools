# Sockslite Pro - Tools

Flutter app for connection profile management, guides, and local UI preview.

## Bundle identifiers

- iOS / Android: `com.sockslite.sshtools`

## App Store submission checklist

Before uploading to App Store Connect, configure `lib/config/store_metadata.dart`:

1. `privacyPolicyUrl` — public HTTPS privacy policy (must match App Store Connect)
2. `supportUrl` — public HTTPS support page
3. `supportEmail` — working support mailbox
4. `appleAppId` — numeric App ID after creating the app record

Copy `StoreMetadata.suggestedReviewNotes` into **App Review Information → Notes**.

The app is a **profile organizer and educational guide**. The preview button is UI-only;
it does not open SSH sessions or VPN tunnels. List this clearly in your App Store description.

## Setup

```bash
flutter pub get
dart run flutter_launcher_icons
flutter run
```

## CI

See `codemagic.yaml` for iOS release workflow. Replace notification email with your own.
