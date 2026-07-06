import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/app_product_info.dart';
import '../services/ads_actions.dart';
import '../services/vpn_settings_launcher.dart';
import '../theme/app_colors.dart';

/// SSH & proxy reference (educational only; no tunnel in this app).
class ConnectionGuideScreen extends StatelessWidget {
  const ConnectionGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        popAfterInterstitial(context, result);
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBlack,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 132,
              backgroundColor: AppColors.navBlueBottom,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
                title: Text(
                  'Connection guide',
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.accentBlue, AppColors.navBlueBottom],
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    AppProductInfo.name,
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Educational reference for SSH, VPN, and proxy concepts. '
                    'No tunnel is created inside this app.',
                    style: GoogleFonts.dmSans(
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _StepCard(
                    step: 1,
                    title: 'What SSH is used for',
                    body:
                        'SSH (Secure Shell) reaches a remote host over an encrypted '
                        'channel—for shell access, SFTP, or port forwarding when your '
                        'client supports it. ${AppProductInfo.name} stores hosts and '
                        'notes locally; connect with a separate SSH client.',
                  ),
                  _StepCard(
                    step: 2,
                    title: 'How VPN works on iOS',
                    body:
                        'A VPN profile routes device traffic through a remote server '
                        'using an encrypted tunnel. Manage profiles under Settings → '
                        'General → VPN & Device Management → VPN.',
                    actionLabel: 'Open VPN settings path',
                    onAction: () {
                      runAfterInterstitial(() => openSystemVpnRelatedSettings());
                    },
                  ),
                  _StepCard(
                    step: 3,
                    title: 'VPN vs SOCKS / HTTP proxy',
                    body:
                        'System VPN tunnels IP traffic for participating apps. A SOCKS '
                        'or HTTP proxy is an address and port for specific app traffic. '
                        'Use saved profile values in whichever client supports them.',
                    actionLabel: 'Open system settings',
                    onAction: () {
                      runAfterInterstitial(() => openSystemVpnRelatedSettings());
                    },
                  ),
                  _StepCard(
                    step: 4,
                    title: 'Split tunneling',
                    body:
                        'Split tunneling sends only part of your traffic through the VPN. '
                        'Availability depends on the VPN technology and profile your '
                        'provider supplies—not something this app toggles.',
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.toggleTileBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.toggleTileBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: AppColors.accentBlue,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Security tip: only store hosts, ports, and notes you are '
                            'comfortable keeping on this device. Profiles are not encrypted '
                            'beyond normal device storage.',
                            style: GoogleFonts.dmSans(
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final int step;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$step',
                  style: GoogleFonts.dmSans(
                    color: AppColors.accentBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: GoogleFonts.dmSans(
              color: Colors.white.withValues(alpha: 0.88),
              fontWeight: FontWeight.w500,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: Text(actionLabel!),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accentBlue,
                side: const BorderSide(color: AppColors.accentBlue),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
