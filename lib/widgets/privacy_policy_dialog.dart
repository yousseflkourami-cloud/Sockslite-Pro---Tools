import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_messenger.dart';
import '../config/app_product_info.dart';
import '../config/store_metadata.dart';
import '../theme/app_colors.dart';

/// In-app privacy summary. Host the definitive policy at [StoreMetadata.privacyPolicyUrl].
void showPrivacyPolicyDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.cardGrey,
      title: Text(
        'Privacy',
        style: GoogleFonts.dmSans(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'What this app does',
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppProductInfo.connectionRealityShort,
              style: GoogleFonts.dmSans(
                color: Colors.white70,
                height: 1.45,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Data on your device',
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Preferences, saved profile notes, and preview UI state are stored '
              'locally on your device (SharedPreferences). No account is required.',
              style: GoogleFonts.dmSans(
                color: Colors.white70,
                height: 1.45,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Advertising',
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This app may show ads through Google AdMob and related ad networks. '
              'Those partners may collect device and usage data to serve and measure '
              'ads, subject to their policies and your consent choices on iOS.',
              style: GoogleFonts.dmSans(
                color: Colors.white70,
                height: 1.45,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'When you share',
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'If you export or share the log or a profile, that content leaves the '
              'device under your control. Email and web links open in other apps.',
              style: GoogleFonts.dmSans(
                color: Colors.white70,
                height: 1.45,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (StoreMetadata.privacyPolicyUri() != null)
          TextButton(
            onPressed: () async {
              final uri = StoreMetadata.privacyPolicyUri();
              if (uri == null) return;
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else {
                if (ctx.mounted) {
                  AppMessenger.show('Could not open the privacy policy URL.');
                }
              }
            },
            child: Text(
              'Full policy',
              style: GoogleFonts.dmSans(
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(
            'OK',
            style: GoogleFonts.dmSans(
              color: AppColors.accentBlue,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}
