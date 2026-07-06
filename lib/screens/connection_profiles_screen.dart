import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../app_messenger.dart';
import '../services/ads_actions.dart';
import '../config/app_product_info.dart';
import '../models/saved_connection_profile.dart';
import '../services/connection_profiles_store.dart';
import '../theme/app_colors.dart';

/// Local-only named endpoints for use in another VPN or proxy client.
class ConnectionProfilesScreen extends StatefulWidget {
  const ConnectionProfilesScreen({super.key});

  @override
  State<ConnectionProfilesScreen> createState() =>
      _ConnectionProfilesScreenState();
}

class _ConnectionProfilesScreenState extends State<ConnectionProfilesScreen> {
  List<SavedConnectionProfile> _profiles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    final list = await ConnectionProfilesStore.loadAll();
    if (!mounted) return;
    setState(() {
      _profiles = list;
      _loading = false;
    });
  }

  Future<void> _persist(List<SavedConnectionProfile> next) async {
    await ConnectionProfilesStore.saveAll(next);
    if (!mounted) return;
    setState(() => _profiles = next);
  }

  Future<void> _shareAll() async {
    if (_profiles.isEmpty) {
      AppMessenger.show('No profiles to share.');
      return;
    }
    final text = ConnectionProfilesStore.exportAllText(_profiles);
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: '${AppProductInfo.name} — profiles',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      AppMessenger.show('Could not open the system share sheet.');
    }
  }

  Future<void> _shareOne(SavedConnectionProfile e) async {
    final text = ConnectionProfilesStore.exportProfileText(e);
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: '${AppProductInfo.name} — ${e.label}',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      AppMessenger.show('Could not open the system share sheet.');
    }
  }

  Future<void> _openAddProfile() async {
    if (!mounted) return;
    runAfterInterstitial(() {
      if (!mounted) return;
      unawaited(_openEditor());
    });
  }

  Future<void> _openEditor({SavedConnectionProfile? existing}) async {
    final result = await showDialog<SavedConnectionProfile>(
      context: context,
      builder: (ctx) => _ProfileEditorDialog(existing: existing),
    );
    if (result == null || !mounted) return;
    final next = List<SavedConnectionProfile>.from(_profiles);
    final i = next.indexWhere((e) => e.id == result.id);
    if (i >= 0) {
      next[i] = result;
    } else {
      next.add(result);
    }
    await _persist(next);
    AppMessenger.show('Profile saved on this device.');
  }

  Future<void> _confirmDelete(SavedConnectionProfile e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardGrey,
        title: Text(
          'Delete profile?',
          style: GoogleFonts.nunito(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          '“${e.label}” will be removed from this device.',
          style: GoogleFonts.nunito(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.nunito(
                color: Colors.white70,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Delete',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final next = _profiles.where((p) => p.id != e.id).toList();
    await _persist(next);
    AppMessenger.show('Profile deleted.');
  }

  String _subtitle(SavedConnectionProfile e) {
    final hostPort = [
      if (e.host.isNotEmpty) e.host,
      if (e.port != null) ':${e.port}',
    ].join();
    final proto = e.protocolNote.trim();
    if (hostPort.isEmpty && proto.isEmpty) return 'Tap to edit · share as text';
    if (proto.isEmpty) return hostPort;
    if (hostPort.isEmpty) return proto;
    return '$hostPort · $proto';
  }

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
              expandedHeight: 120,
              backgroundColor: AppColors.navBlueBottom,
              foregroundColor: Colors.white,
              actions: [
                IconButton(
                  tooltip: 'Share all as text',
                  onPressed: _profiles.isEmpty ? null : () => unawaited(_shareAll()),
                  icon: const Icon(Icons.ios_share_outlined),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
                title: Text(
                  'Saved profiles',
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.navBlueTop, AppColors.navBlueBottom],
                    ),
                  ),
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accentBlue),
                ),
              )
            else if (_profiles.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyProfiles(onAdd: () => unawaited(_openAddProfile())),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                sliver: SliverList.separated(
                  itemCount: _profiles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final e = _profiles[i];
                    return _ProfileTile(
                      profile: e,
                      subtitle: _subtitle(e),
                      onTap: () => unawaited(_openEditor(existing: e)),
                      onShare: () => unawaited(_shareOne(e)),
                      onDelete: () => unawaited(_confirmDelete(e)),
                    );
                  },
                ),
              ),
          ],
        ),
        floatingActionButton: _loading || _profiles.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => unawaited(_openAddProfile()),
                backgroundColor: AppColors.accentBlue,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add),
                label: Text(
                  'Add profile',
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w700),
                ),
              ),
      ),
    );
  }
}

class _EmptyProfiles extends StatelessWidget {
  const _EmptyProfiles({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 56,
            color: Colors.white.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 16),
          Text(
            'No profiles yet',
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Store hosts, ports, and notes for your SSH or proxy client. '
            'Local reference only—no tunnel is created here.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              color: Colors.white60,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Create first profile'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.profile,
    required this.subtitle,
    required this.onTap,
    required this.onShare,
    required this.onDelete,
  });

  final SavedConnectionProfile profile;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.headerBar,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.dns_outlined,
                  color: AppColors.accentBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.label,
                      style: GoogleFonts.dmSans(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(
                        color: Colors.white54,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onShare,
                icon: const Icon(Icons.ios_share_outlined, color: Colors.white54),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: AppColors.proRed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileEditorDialog extends StatefulWidget {
  const _ProfileEditorDialog({this.existing});

  final SavedConnectionProfile? existing;

  @override
  State<_ProfileEditorDialog> createState() => _ProfileEditorDialogState();
}

class _ProfileEditorDialogState extends State<_ProfileEditorDialog> {
  late final TextEditingController _label;
  late final TextEditingController _protocol;
  late final TextEditingController _host;
  late final TextEditingController _port;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _label = TextEditingController(text: e?.label ?? '');
    _protocol = TextEditingController(text: e?.protocolNote ?? '');
    _host = TextEditingController(text: e?.host ?? '');
    _port = TextEditingController(
      text: (e != null && e.port != null) ? '${e.port}' : '',
    );
    _notes = TextEditingController(text: e?.notes ?? '');
  }

  @override
  void dispose() {
    _label.dispose();
    _protocol.dispose();
    _host.dispose();
    _port.dispose();
    _notes.dispose();
    super.dispose();
  }

  InputDecoration _dec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.nunito(color: Colors.white38),
      filled: true,
      fillColor: AppColors.toggleTileBg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.toggleTileBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accentBlue),
      ),
    );
  }

  void _save() {
    final label = _label.text.trim();
    if (label.isEmpty) {
      AppMessenger.show('Enter a label for this profile.');
      return;
    }
    final portRaw = _port.text.trim();
    int? port;
    if (portRaw.isNotEmpty) {
      port = int.tryParse(portRaw);
      if (port == null || port < 1 || port > 65535) {
        AppMessenger.show('Port must be a number between 1 and 65535, or empty.');
        return;
      }
    }
    final id = widget.existing?.id ??
        '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(0xFFFFFF)}';
    Navigator.of(context).pop(
      SavedConnectionProfile(
        id: id,
        label: label,
        protocolNote: _protocol.text.trim(),
        host: _host.text.trim(),
        port: port,
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardGrey,
      title: Text(
        widget.existing == null ? 'New profile' : 'Edit profile',
        style: GoogleFonts.nunito(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Stored only on this device. Use these values in your VPN or proxy client.',
              style: GoogleFonts.nunito(
                color: Colors.white60,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _label,
              style: GoogleFonts.nunito(color: Colors.white),
              decoration: _dec('Label (required) e.g. Office Wi‑Fi'),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _protocol,
              style: GoogleFonts.nunito(color: Colors.white),
              decoration: _dec('Protocol / type e.g. IKEv2, SOCKS5'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _host,
              style: GoogleFonts.nunito(color: Colors.white),
              decoration: _dec('Host or hostname'),
              autocorrect: false,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _port,
              style: GoogleFonts.nunito(color: Colors.white),
              decoration: _dec('Port (optional)'),
              keyboardType: TextInputType.number,
              autocorrect: false,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notes,
              style: GoogleFonts.nunito(color: Colors.white),
              maxLines: 3,
              maxLength: 500,
              decoration: _dec('Notes e.g. streaming region').copyWith(
                counterText: '',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => popAfterInterstitial(context),
          child: Text(
            'Cancel',
            style: GoogleFonts.nunito(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(
            'Save',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
