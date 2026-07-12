import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/enums.dart';

/// Small pill showing an application's status, colour-coded like the mockup
/// (amber "Under review", green "Shortlisted", etc.).
class ApplicationStatusBadge extends StatelessWidget {
  const ApplicationStatusBadge(this.status, {super.key});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      ApplicationStatus.applied => (
          AppColors.statusReviewBg,
          AppColors.statusReviewFg
        ),
      ApplicationStatus.shortlisted => (
          AppColors.statusShortlistBg,
          AppColors.statusShortlistFg
        ),
      ApplicationStatus.interview => (
          AppColors.statusAcceptedBg,
          AppColors.statusAcceptedFg
        ),
      ApplicationStatus.accepted => (
          AppColors.statusShortlistBg,
          AppColors.statusShortlistFg
        ),
      ApplicationStatus.rejected => (
          AppColors.statusClosedBg,
          AppColors.statusClosedFg
        ),
    };

    return _Pill(text: status.label, bg: bg, fg: fg);
  }
}

/// Pill showing a startup's verification state.
class VerificationBadge extends StatelessWidget {
  const VerificationBadge(this.status, {super.key});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      VerificationStatus.verified => (
          AppColors.statusShortlistBg,
          AppColors.statusShortlistFg,
          Icons.verified_rounded,
        ),
      VerificationStatus.pending => (
          AppColors.statusReviewBg,
          AppColors.statusReviewFg,
          Icons.hourglass_top_rounded,
        ),
      VerificationStatus.rejected => (
          AppColors.statusClosedBg,
          AppColors.statusClosedFg,
          Icons.block_rounded,
        ),
    };

    return _Pill(text: status.label, bg: bg, fg: fg, icon: icon);
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.bg,
    required this.fg,
    this.icon,
  });

  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
