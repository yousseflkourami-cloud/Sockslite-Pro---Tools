/// Product copy used for App Store–aligned disclosure (what the app actually does).
///
/// The in-app preview / “session” experience is a **local UI and preferences**
/// layer. A full iOS VPN (traffic routing) requires a Network Extension, server
/// infrastructure, and entitlements—out of scope for this client unless you add them.
abstract final class AppProductInfo {
  static const String name = 'Sockslite Pro - Tools';

  /// Short brand line for compact UI (banner, badges).
  static const String brandShort = 'SOCKSLITE PRO';

  /// Subtitle shown under brand in headers and splash.
  static const String brandTagline = 'Tools';

  /// Shown on the home screen and in settings.
  static const String connectionRealityShort =
      'Profile organizer and local UI preview only. Does not open SSH sessions, '
      'create VPN profiles, or route device traffic.';

  /// First-run legal / App Store aligned summary.
  static const String legalProductParagraph =
      'Use this app only for lawful network awareness, organizing connection '
      'profile notes, and educational reference—in compliance with applicable '
      'laws and service agreements.';

  /// What the app does and does not do (legal screen, review notes).
  static const String appCapabilityDisclosure =
      '$name stores SSH/VPN/proxy profile notes on your device '
      'and provides an educational connection guide. The preview button toggles '
      'an in-app demo only—it does not connect to servers, install VPN profiles, '
      'or use Network Extension APIs. Upload/download figures during preview are '
      'simulated for demonstration.';

  static const String settingsReality =
      'These switches save preferences on this device for your next preview. '
      'They do not modify iOS system VPN, carrier APN, or routing by themselves.';

  static const String previewOnMessage =
      'Preview on (UI only). No VPN profile, SSH session, or traffic routing.';

  static const String previewOffMessage = 'Preview off (UI only).';
}
