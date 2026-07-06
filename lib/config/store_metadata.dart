import 'package:flutter/foundation.dart';

import 'app_product_info.dart';

/// Publisher-only values for App Store submission and in-app links.
///
/// Before release, set at minimum:
/// - [appleAppId] — numeric App ID from App Store Connect (for rate/open links).
/// - [privacyPolicyUrl] — public HTTPS URL (must match App Store Connect).
/// - [supportUrl] — public support page (HTTPS; App Store Connect Support URL).
/// - [supportEmail] — working mailbox shown to users and in review notes.
abstract final class StoreMetadata {
  static const String appleAppId = '';

  /// Public privacy policy page (HTTPS). Required for App Store submission.
  static const String privacyPolicyUrl =
      'https://sites.google.com/view/sockslite-pro---ssh-tools/home';

  /// Terms of use / EULA (HTTPS).
  static const String termsOfUseUrl = '';

  /// Public support page (HTTPS), e.g. Google Sites — use same URL in App Store Connect.
  static const String supportUrl =
      'https://sites.google.com/view/sockslite-pro---ssh-tool/home';

  /// Shown in mailto and support flows. Replace before submission.
  static const String supportEmail = 'Hany05dev@outlook.com';

  static const String telegramUrl = '';
  static const String instagramUrl = '';

  /// True when minimum App Store URLs and support contact are configured.
  static bool get isReadyForAppStoreRelease =>
      privacyPolicyUrl.startsWith('https://') &&
      supportUrl.startsWith('https://') &&
      supportEmail.isNotEmpty &&
      !supportEmail.contains('example.com');

  static Uri? _parseHttpUrl(String value) {
    if (value.isEmpty) return null;
    final u = Uri.tryParse(value);
    if (u == null || !u.hasScheme || u.host.isEmpty) return null;
    if (u.scheme != 'https' && u.scheme != 'http') return null;
    return u;
  }

  static Uri? privacyPolicyUri() => _parseHttpUrl(privacyPolicyUrl);
  static Uri? termsOfUseUri() => _parseHttpUrl(termsOfUseUrl);
  static Uri? supportUri() => _parseHttpUrl(supportUrl);
  static Uri? telegramUri() => _parseHttpUrl(telegramUrl);
  static Uri? instagramUri() => _parseHttpUrl(instagramUrl);

  static Uri iosStoreListingUri() {
    if (appleAppId.isEmpty) {
      return Uri.parse('https://apps.apple.com');
    }
    return Uri.parse('https://apps.apple.com/app/id$appleAppId');
  }

  static Uri androidStoreFrontUri() =>
      Uri.parse('https://play.google.com/store');

  static Uri storeFrontUriForCurrentPlatform() {
    final android =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return android ? androidStoreFrontUri() : iosStoreListingUri();
  }

  static Uri? mailtoSupportUri() {
    if (supportEmail.isEmpty) return null;
    final q = Uri.encodeComponent('${AppProductInfo.name} support');
    return Uri.parse('mailto:$supportEmail?subject=$q');
  }

  /// Suggested text for App Store Connect → App Review Information → Notes.
  static String get suggestedReviewNotes => '''
${AppProductInfo.appCapabilityDisclosure}

No login is required. Saved profiles are stored locally with SharedPreferences.
Ads may appear (AdMob and related networks). Privacy policy: ${privacyPolicyUrl.isEmpty ? '[set privacyPolicyUrl before submit]' : privacyPolicyUrl}
Support: ${supportUrl.isEmpty ? '[set supportUrl before submit]' : supportUrl}
''';
}
