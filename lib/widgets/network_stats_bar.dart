import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Two metric tiles for upload/download (display-only).
class NetworkStatsBar extends StatelessWidget {
  const NetworkStatsBar({
    super.key,
    required this.uploadBytes,
    required this.downloadBytes,
  });

  final int uploadBytes;
  final int downloadBytes;

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const u = 1024;
    if (bytes < u) return '$bytes B';
    if (bytes < u * u) {
      final kb = bytes / u;
      return '${kb < 10 ? kb.toStringAsFixed(1) : kb.toStringAsFixed(0)} KB';
    }
    final mb = bytes / (u * u);
    return '${mb < 10 ? mb.toStringAsFixed(2) : mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricTile(
            label: 'Upload',
            value: formatBytes(uploadBytes),
            icon: Icons.north_east_rounded,
            accent: AppColors.yellowIconBg,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricTile(
            label: 'Download',
            value: formatBytes(downloadBytes),
            icon: Icons.south_west_rounded,
            accent: AppColors.accentBlue,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.dmSans(
                  color: Colors.white60,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
              Text(
                ' (demo)',
                style: GoogleFonts.dmSans(
                  color: Colors.white38,
                  fontWeight: FontWeight.w500,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.robotoMono(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
