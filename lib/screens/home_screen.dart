import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_messenger.dart';
import '../config/app_product_info.dart';
import '../services/ads_actions.dart';
import '../services/settings_persistence.dart';
import '../theme/app_colors.dart';
import 'connection_profiles_screen.dart';
import 'connection_guide_screen.dart';
import '../widgets/ajustes_dialog.dart';
import '../widgets/banner_ad_slot.dart';
import '../widgets/ferramentas_dialog.dart';
import '../widgets/network_stats_bar.dart';
import '../widgets/registro_dialog.dart';
import '../widgets/selection_card.dart';

/// Dashboard-style home: drawer shortcuts, session card, flat bottom nav.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

String _formatRemainingConnection(int seconds) {
  final s = seconds.clamp(0, 86400 * 999);
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  if (h > 0) {
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${sec.toString().padLeft(2, '0')}';
  }
  return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  bool _vpnOn = false;

  int _remainingSeconds = SettingsPersistence.defaultConnectionRemainingSeconds;
  Timer? _connectionTicker;
  Timer? _statsTicker;
  int _uploadBytes = 0;
  int _downloadBytes = 0;
  String _serverProfile = SettingsPersistence.serverProfileRandom;

  @override
  void initState() {
    super.initState();
    unawaited(_loadVpnState());
    unawaited(_loadServerProfile());
  }

  Future<void> _loadServerProfile() async {
    final profile = await SettingsPersistence.loadServerProfile();
    if (!mounted) return;
    setState(() => _serverProfile = profile);
  }

  @override
  void dispose() {
    _connectionTicker?.cancel();
    _statsTicker?.cancel();
    super.dispose();
  }

  Future<void> _loadVpnState() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _vpnOn = p.getBool('vpn_ui_connected') ?? false;
      _remainingSeconds =
          p.getInt(SettingsPersistence.connectionRemainingSecondsKey) ??
          SettingsPersistence.defaultConnectionRemainingSeconds;
    });
    _syncConnectionTicker();
    _syncStatsTicker();
  }

  void _syncStatsTicker() {
    _statsTicker?.cancel();
    _statsTicker = null;
    if (!_vpnOn) {
      if (_uploadBytes != 0 || _downloadBytes != 0) {
        setState(() {
          _uploadBytes = 0;
          _downloadBytes = 0;
        });
      }
      return;
    }
    final rnd = math.Random();
    final randomStyle =
        _serverProfile == SettingsPersistence.serverProfileRandom;
    _statsTicker = Timer.periodic(const Duration(milliseconds: 750), (_) {
      if (!mounted || !_vpnOn) return;
      setState(() {
        if (randomStyle) {
          _uploadBytes += rnd.nextInt(380) + 40;
          _downloadBytes += rnd.nextInt(1400) + 120;
        } else {
          _uploadBytes += rnd.nextInt(100) + 70;
          _downloadBytes += rnd.nextInt(220) + 280;
        }
      });
    });
  }

  Future<void> _persistVpnState(bool on) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('vpn_ui_connected', on);
  }

  Future<void> _persistRemainingSeconds() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(
      SettingsPersistence.connectionRemainingSecondsKey,
      _remainingSeconds,
    );
  }

  void _syncConnectionTicker() {
    _connectionTicker?.cancel();
    _connectionTicker = null;
    if (!_vpnOn || _remainingSeconds <= 0) return;
    _connectionTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _remainingSeconds <= 0) return;
      setState(() {
        _remainingSeconds--;
        unawaited(_persistRemainingSeconds());
        if (_remainingSeconds <= 0) {
          _connectionTicker?.cancel();
          _connectionTicker = null;
        }
      });
    });
  }

  Future<void> _addRemainingTime() async {
    const bonus = 3600;
    setState(() => _remainingSeconds += bonus);
    await _persistRemainingSeconds();
    if (!mounted) return;
    if (_vpnOn && _connectionTicker == null) {
      _syncConnectionTicker();
    }
    AppMessenger.show('Added 1 hour to demo timer (UI only).');
  }

  void _clearNavHighlight() {
    if (mounted) setState(() => _navIndex = 0);
  }

  Future<void> _refreshServers() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(
      'last_server_refresh_ms',
      DateTime.now().millisecondsSinceEpoch,
    );
    if (!mounted) return;
    AppMessenger.show('Server list refreshed.');
  }

  void _openConnectionGuide() {
    if (!mounted) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ConnectionGuideScreen()),
    );
  }

  void _openSavedProfiles() {
    if (!mounted) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const ConnectionProfilesScreen(),
      ),
    );
  }

  void _toggleConnection() {
    final next = !_vpnOn;
    setState(() => _vpnOn = next);
    unawaited(_persistVpnState(next));
    _syncConnectionTicker();
    _syncStatsTicker();
    AppMessenger.show(
      next ? AppProductInfo.previewOnMessage : AppProductInfo.previewOffMessage,
    );
  }

  void _onConnectTap() {
    if (_vpnOn) {
      runAfterRewarded(() {
        if (!mounted) return;
        _toggleConnection();
      });
    } else {
      _toggleConnection();
    }
  }

  void _onNavTap(int index) {
    if (!mounted) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        break;
      case 1:
        showAjustesDialog(context).whenComplete(_clearNavHighlight);
        break;
      case 2:
        showRegistroDialog(context).whenComplete(_clearNavHighlight);
        break;
      case 3:
        showFerramentasDialog(context).whenComplete(_clearNavHighlight);
        break;
    }
  }

  Future<void> _selectServerProfile(String profile, String message) async {
    runAfterInterstitial(() async {
      if (!mounted) return;
      await SettingsPersistence.saveServerProfile(profile);
      setState(() => _serverProfile = profile);
      if (_vpnOn) _syncStatsTicker();
      AppMessenger.show(message);
    });
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final timeLabel = _formatRemainingConnection(_remainingSeconds);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBlack,
      drawer: _AppDrawer(
        onGuide: () => runAfterRewarded(_openConnectionGuide),
        onProfiles: () => runAfterInterstitial(_openSavedProfiles),
        onRefresh: () => runAfterInterstitial(() => unawaited(_refreshServers())),
      ),
      body: Column(
        children: [
          _DashboardHeader(topInset: topInset),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                _TimeBalanceCard(
                  timeLabel: timeLabel,
                  onExtend: () {
                    runAfterRewarded(() {
                      if (!mounted) return;
                      unawaited(_addRemainingTime());
                    });
                  },
                ),
                const SizedBox(height: 14),
                _SessionStatusCard(
                  active: _vpnOn,
                  onConnectTap: _onConnectTap,
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: _vpnOn
                      ? Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: NetworkStatsBar(
                            uploadBytes: _uploadBytes,
                            downloadBytes: _downloadBytes,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 20),
                Text(
                  'ROUTING PRESET',
                  style: GoogleFonts.dmSans(
                    color: Colors.white54,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                _PresetSegment(
                  randomSelected:
                      _serverProfile == SettingsPersistence.serverProfileRandom,
                  autoSelected:
                      _serverProfile == SettingsPersistence.serverProfileAuto,
                  onRandom: () => _selectServerProfile(
                    SettingsPersistence.serverProfileRandom,
                    'Saved: random preset — demo stats jump more while '
                        'connected (UI only, not a real server).',
                  ),
                  onAuto: () => _selectServerProfile(
                    SettingsPersistence.serverProfileAuto,
                    'Saved: automatic preset — demo stats stay steadier while '
                        'connected (UI only, not protocol routing).',
                  ),
                ),
                const SizedBox(height: 18),
                _InfoPanel(active: _vpnOn),
                const SizedBox(height: 18),
                Text(
                  'WORKSPACE',
                  style: GoogleFonts.dmSans(
                    color: Colors.white54,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                SelectionCard(
                  title: 'SSH connection guide',
                  subtitle: 'Learn VPN, proxy, and SSH basics',
                  selected: false,
                  onTap: () => runAfterRewarded(_openConnectionGuide),
                  leading: _LeadingBadge(
                    color: AppColors.accentBlue,
                    icon: Icons.terminal_rounded,
                  ),
                ),
                SelectionCard(
                  title: 'Saved profiles',
                  subtitle: 'Hosts and ports stored on this device',
                  selected: false,
                  onTap: () => runAfterInterstitial(_openSavedProfiles),
                  leading: _LeadingBadge(
                    color: AppColors.primaryGreen,
                    icon: Icons.storage_rounded,
                  ),
                ),
                SelectionCard(
                  title: 'Refresh server list',
                  subtitle: 'Update local demo server cache',
                  selected: false,
                  onTap: () => runAfterInterstitial(
                    () => unawaited(_refreshServers()),
                  ),
                  leading: _LeadingBadge(
                    color: AppColors.navBlueTop,
                    icon: Icons.refresh_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdSlot(),
          _FlatNavBar(selectedIndex: _navIndex, onTap: _onNavTap),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(8, topInset + 4, 16, 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [AppColors.navBlueBottom, AppColors.accentBlue],
        ),
      ),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => IconButton(
              onPressed: () => Scaffold.of(ctx).openDrawer(),
              icon: const Icon(Icons.menu_rounded, color: Colors.white),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppProductInfo.brandShort,
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    letterSpacing: 0.6,
                  ),
                ),
                Text(
                  '${AppProductInfo.brandTagline} workspace',
                  style: GoogleFonts.dmSans(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/app_icon.png',
              width: 42,
              height: 42,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionStatusCard extends StatelessWidget {
  const _SessionStatusCard({
    required this.active,
    required this.onConnectTap,
  });

  final bool active;
  final VoidCallback onConnectTap;

  @override
  Widget build(BuildContext context) {
    final accent = active ? AppColors.toggleGreen : AppColors.accentBlue;
    final borderColors = active
        ? [AppColors.toggleGreen, AppColors.primaryGreen]
        : [AppColors.accentBlue, AppColors.navBlueBottom];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: borderColors,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: active ? 0.35 : 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        decoration: BoxDecoration(
          color: AppColors.cardGrey,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accent.withValues(alpha: 0.28),
                        accent.withValues(alpha: 0.12),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Icon(
                    active ? Icons.play_circle_filled_rounded : Icons.play_circle_outline_rounded,
                    color: accent,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'SESSION PREVIEW',
                          style: GoogleFonts.dmSans(
                            color: accent,
                            fontWeight: FontWeight.w800,
                            fontSize: 9,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        active ? 'Preview active' : 'Preview off',
                        style: GoogleFonts.dmSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!active) ...[
              const SizedBox(height: 12),
              Text(
                'Start preview to explore the in-app',
                style: GoogleFonts.dmSans(
                  color: Colors.white60,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 16),
            _PreviewActionButton(active: active, onTap: onConnectTap),
          ],
        ),
      ),
    );
  }
}

class _PreviewActionButton extends StatelessWidget {
  const _PreviewActionButton({
    required this.active,
    required this.onTap,
  });

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gradient = active
        ? const LinearGradient(
            colors: [AppColors.toggleGreen, AppColors.primaryGreen],
          )
        : const LinearGradient(
            colors: [AppColors.accentBlue, AppColors.navBlueBottom],
          );
    final shadowColor =
        active ? AppColors.toggleGreen : AppColors.accentBlue;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  active ? Icons.stop_circle_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Text(
                  active ? 'End preview' : 'Start preview',
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeBalanceCard extends StatelessWidget {
  const _TimeBalanceCard({
    required this.timeLabel,
    required this.onExtend,
  });

  final String timeLabel;
  final VoidCallback onExtend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.toggleTileBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.toggleTileBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule_rounded, color: AppColors.accentBlue, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'timer (UI)',
                  style: GoogleFonts.dmSans(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  timeLabel,
                  style: GoogleFonts.robotoMono(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 22,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onExtend,
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: Text(
              '+1 hr',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w700),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accentBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetSegment extends StatelessWidget {
  const _PresetSegment({
    required this.randomSelected,
    required this.autoSelected,
    required this.onRandom,
    required this.onAuto,
  });

  final bool randomSelected;
  final bool autoSelected;
  final VoidCallback onRandom;
  final VoidCallback onAuto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.headerBar,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PresetTab(
              label: 'Random',
              subtitle: 'Busier demo',
              icon: Icons.shuffle_rounded,
              selected: randomSelected,
              onTap: onRandom,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _PresetTab(
              label: 'Automatic',
              subtitle: 'Calmer demo',
              icon: Icons.auto_mode_rounded,
              selected: autoSelected,
              onTap: onAuto,
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetTab extends StatelessWidget {
  const _PresetTab({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.accentBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.dmSans(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontWeight: FontWeight.w500,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border(
          left: BorderSide(
            color: active ? AppColors.toggleGreen : AppColors.accentBlue,
            width: 4,
          ),
        ),
      ),
      child: Text(
        AppProductInfo.connectionRealityShort,
        style: GoogleFonts.dmSans(
          color: Colors.white70,
          fontWeight: FontWeight.w500,
          fontSize: 12,
          height: 1.45,
        ),
      ),
    );
  }
}

class _LeadingBadge extends StatelessWidget {
  const _LeadingBadge({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.onGuide,
    required this.onProfiles,
    required this.onRefresh,
  });

  final VoidCallback onGuide;
  final VoidCallback onProfiles;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.headerBar,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.navBlueTop, AppColors.navBlueBottom],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppProductInfo.name,
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Quick navigation',
                    style: GoogleFonts.dmSans(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            _DrawerTile(
              icon: Icons.menu_book_outlined,
              label: 'Connection guide',
              onTap: onGuide,
            ),
            _DrawerTile(
              icon: Icons.folder_special_outlined,
              label: 'Saved profiles',
              onTap: onProfiles,
            ),
            _DrawerTile(
              icon: Icons.sync_rounded,
              label: 'Refresh servers',
              onTap: onRefresh,
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppProductInfo.settingsReality,
                style: GoogleFonts.dmSans(
                  color: Colors.white38,
                  fontSize: 10,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.accentBlue),
      title: Text(
        label,
        style: GoogleFonts.dmSans(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}

class _FlatNavBar extends StatelessWidget {
  const _FlatNavBar({
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Home'),
    (Icons.tune_outlined, Icons.tune_rounded, 'Settings'),
    (Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Log'),
    (Icons.apps_outlined, Icons.apps_rounded, 'Tools'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardGrey,
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      padding: EdgeInsets.fromLTRB(8, 6, 8, bottom + 6),
      child: Row(
        children: List.generate(_items.length, (i) {
          final selected = selectedIndex == i;
          final item = _items[i];
          return Expanded(
            child: InkWell(
              onTap: () => onTap(i),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? item.$2 : item.$1,
                      color: selected ? AppColors.accentBlue : Colors.white54,
                      size: 22,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.$3,
                      style: GoogleFonts.dmSans(
                        color: selected ? AppColors.accentBlue : Colors.white54,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
