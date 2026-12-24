import 'package:flutter/material.dart';
import 'care360_dashboard_style.dart';
import 'care360_navigation_copy.dart';

/// Only the host may decide that both appointment reads have been verified.
/// Never use this widget to represent an unavailable/stale response.
class Care360VerifiedAppointmentsEmpty extends StatelessWidget {
  const Care360VerifiedAppointmentsEmpty({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
    child: Material(
      key: const Key('plus-verified-appointments-empty'),
      color: Care360DashboardStyle.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Care360DashboardStyle.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Care360DashboardStyle.iconSurface,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.event_available_outlined,
                color: Care360DashboardStyle.accent, size: 26),
            ),
            const SizedBox(height: 12),
            Semantics(header: true, child: Text(
              care360NavigationText(context,
                'plus_dashboard_empty', 'No upcoming appointments'),
              style: const TextStyle(
                color: Care360DashboardStyle.ink,
                fontSize: 20, fontWeight: FontWeight.w800,
              ),
            )),
            const SizedBox(height: 6),
            Text(care360NavigationText(context,
              'plus_dashboard_empty_detail',
              'New appointments will appear here. Review your schedule above.'),
              style: const TextStyle(
                color: Care360DashboardStyle.muted,
                fontSize: 14, height: 1.4,
              )),
          ],
        ),
      ),
    ),
  );
}

/// The host's active read, never an empty result. No fabricated count or data.
class Care360AppointmentsLoading extends StatelessWidget {
  const Care360AppointmentsLoading({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    key: const Key('plus-appointments-loading'),
    padding: const EdgeInsets.all(24),
    child: Center(child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(strokeWidth: 3),
        const SizedBox(height: 14),
        Text(care360NavigationText(context,
          'plus_dashboard_loading', 'Loading appointments…'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Care360DashboardStyle.muted,
            fontSize: 14, height: 1.4)),
      ],
    )),
  );
}
