import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_messenger.dart';
import '../services/ads_actions.dart';
import '../config/app_product_info.dart';
import '../config/store_metadata.dart';
import '../theme/app_colors.dart';
import 'home_screen.dart';

/// Legal disclosure with hero header and stacked actions.
class LegalNoticeScreen extends StatelessWidget {
  const LegalNoticeScreen({super.key});

  Future<void> _accept(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('legal_accepted', true);
    if (!context.mounted) return;
    markAppOpenGatePassed();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showAppOpenAfterLegalGate();
    });
  }

  Future<void> _openIfPresent(BuildContext context, Uri? uri) async {
    if (uri == null) {
      AppMessenger.show('Add the URL in app configuration before release.');
      return;
    }
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        AppMessenger.show('Could not open the link.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bodyStyle = GoogleFonts.dmSans(
      fontWeight: FontWeight.w500,
      fontSize: 13,
      color: Colors.white.withValues(alpha: 0.92),
      height: 1.5,
    );
    final termsUri = StoreMetadata.termsOfUseUri();
    final privacyUri = StoreMetadata.privacyPolicyUri();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBlack,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.splashBlue, AppColors.navBlueBottom],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.gavel_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Legal conduct',
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Review before using ${AppProductInfo.name}.',
                    style: GoogleFonts.dmSans(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _LegalBlock(
                      title: 'What this app does',
                      body: AppProductInfo.appCapabilityDisclosure,
                      style: bodyStyle,
                    ),
                    _LegalBlock(
                      title: 'Lawful use only',
                      body:
                          'This app is intended for lawful privacy, personal network '
                          'awareness, organizing connection profile notes, and '
                          'educational reference.',
                      style: bodyStyle,
                    ),
                    _LegalBlock(
                      title: 'Your responsibility',
                      body:
                          'Use this app only in compliance with applicable laws, platform '
                          'rules, service provider terms, and any agreements that apply to '
                          'your network or online activity.',
                      style: bodyStyle,
                    ),
                    _LegalBlock(
                      title: 'Prohibited activity',
                      body:
                          'Illegal, harmful, abusive, or unauthorized activity is strictly '
                          'prohibited—including child exploitation, terrorism, fraud, '
                          'unauthorized access, cyber attacks, harassment, or any other '
                          'illegal conduct.',
                      style: bodyStyle,
                    ),
                    _LegalBlock(
                      title: 'Cooperation & consent',
                      body:
                          'The company may cooperate with law enforcement or regulators when '
                          'required or permitted by law. By continuing, you agree to use this '
                          'app responsibly and legally.',
                      style: bodyStyle,
                    ),
                    if (termsUri != null || privacyUri != null) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (termsUri != null)
                            OutlinedButton(
                              onPressed: () =>
                                  unawaited(_openIfPresent(context, termsUri)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.accentBlue,
                                side: const BorderSide(
                                  color: AppColors.accentBlue,
                                ),
                              ),
                              child: const Text('Terms of use'),
                            ),
                          if (privacyUri != null)
                            OutlinedButton(
                              onPressed: () => unawaited(
                                _openIfPresent(context, privacyUri),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.accentBlue,
                                side: const BorderSide(
                                  color: AppColors.accentBlue,
                                ),
                              ),
                              child: const Text('Privacy policy'),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      AppMessenger.show(
                        'You must accept the terms above to use '
                        '${AppProductInfo.name}.',
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'I decline',
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => unawaited(_accept(context)),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accentBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'I accept and continue',
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalBlock extends StatelessWidget {
  const _LegalBlock({
    required this.title,
    required this.body,
    required this.style,
  });

  final String title;
  final String body;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardGrey,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.dmSans(
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(body, style: style),
          ],
        ),
      ),
    );
  }
}
