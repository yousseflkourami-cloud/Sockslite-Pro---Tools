import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/connection_profiles_screen.dart';
import '../services/ads_actions.dart';
import '../screens/connection_guide_screen.dart';
import '../services/tool_actions.dart';
import '../theme/app_colors.dart';
import '../util/push_after_dialog.dart';
import 'privacy_policy_dialog.dart';

Future<void> showFerramentasDialog(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tools',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const _FerramentasBody();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

class _Tool {
  const _Tool(this.id, this.label, this.icon, this.color);
  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

class _FerramentasBody extends StatelessWidget {
  const _FerramentasBody();

  /// Platform-appropriate store label on iOS vs Android.
  static List<_Tool> _tools() {
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final lojaLabel = isAndroid ? 'GOOGLE PLAY' : 'APP STORE';
    final list = <_Tool>[
      const _Tool('apn', 'APN', Icons.sim_card, Color(0xFF90CAF9)),
      const _Tool(
        'rede_movel',
        'MOBILE NETWORK',
        Icons.signal_cellular_alt,
        Color(0xFF81C784),
      ),
      const _Tool('rotear', 'ROUTE', Icons.cloud_outlined, Color(0xFF64B5F6)),
      const _Tool(
        'connection_guide',
        'CONNECTION GUIDE',
        Icons.menu_book_outlined,
        Color(0xFF4FC3F7),
      ),
      const _Tool(
        'saved_profiles',
        'SAVED PROFILES',
        Icons.folder_special_outlined,
        Color(0xFFAED581),
      ),
      const _Tool('speed', 'SPEED TEST', Icons.speed, Color(0xFFFFB74D)),
      const _Tool(
        'bateria',
        'BATTERY',
        Icons.battery_charging_full,
        Color(0xFFFFF176),
      ),
      _Tool('store', lojaLabel, Icons.play_arrow_rounded, Color(0xFF64B5F6)),
      const _Tool(
        'contato',
        'CONTACT',
        Icons.email_outlined,
        Color(0xFF42A5F5),
      ),
      const _Tool('telegram', 'TELEGRAM', Icons.send, Color(0xFF29B6F6)),
      const _Tool(
        'avaliar',
        'RATE APP',
        Icons.thumb_up_alt_outlined,
        Color(0xFFFFB74D),
      ),
      const _Tool(
        'instagram',
        'INSTAGRAM',
        Icons.camera_alt_outlined,
        Color(0xFFE040FB),
      ),
      const _Tool(
        'restaurar',
        'RESTORE',
        Icons.cleaning_services_outlined,
        Color(0xFFB0BEC5),
      ),
      const _Tool(
        'privacy',
        'PRIVACY',
        Icons.privacy_tip_outlined,
        Color(0xFFFFEE58),
      ),
    ];
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final tools = _tools();
    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: double.infinity,
          height: math.min(680, MediaQuery.sizeOf(context).height * 0.82),
          decoration: BoxDecoration(
            color: AppColors.scaffoldBlack,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.modalBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 8, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tool shelf',
                        style: GoogleFonts.dmSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => popAfterInterstitial(context),
                      icon: const Icon(Icons.close_rounded, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                  itemCount: tools.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, i) => _ToolTile(tool: tools[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.tool});

  final _Tool tool;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.headerBar,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (tool.id == 'privacy') {
            if (context.mounted) showPrivacyPolicyDialog(context);
            return;
          }
          if (tool.id == 'connection_guide') {
            runAfterRewarded(() {
              if (!context.mounted) return;
              pushAfterClosingDialog(context, const ConnectionGuideScreen());
            });
            return;
          }
          if (tool.id == 'saved_profiles') {
            runAfterInterstitial(() {
              if (!context.mounted) return;
              pushAfterClosingDialog(context, const ConnectionProfilesScreen());
            });
            return;
          }
          runAfterInterstitial(() {
            unawaited(runToolAction(tool.id));
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: tool.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(tool.icon, color: tool.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tool.label,
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white30),
            ],
          ),
        ),
      ),
    );
  }
}
