import 'package:flutter/material.dart';
import 'care360_dashboard_style.dart';
import 'care360_navigation_copy.dart';

enum Care360ProfessionalDestination {
  appointments,
  schedule,
  notes,
  messages,
}

/// Navigation only. Clinical content remains in its existing guarded screens.
class Care360ProfessionalQuickActions extends StatelessWidget {
  const Care360ProfessionalQuickActions({
    super.key,
    required this.onOpen,
  });

  final ValueChanged<Care360ProfessionalDestination> onOpen;

  static const _entries = <_QuickAction>[
    _QuickAction(Care360ProfessionalDestination.appointments,
        'drawer_appointments', 'Appointments',
        'Review consultations', Icons.calendar_month_outlined),
    _QuickAction(Care360ProfessionalDestination.schedule,
        'schedule_schedule_title', 'Schedule',
        'Manage availability', Icons.access_time_rounded),
    _QuickAction(Care360ProfessionalDestination.notes,
        'drawer_notes', 'Clinical notes',
        'Open your clinical workspace', Icons.description_outlined),
    _QuickAction(Care360ProfessionalDestination.messages,
        'chats', 'Messages',
        'Open conversations', Icons.chat_bubble_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const Key('care360-plus-dashboard-hero'),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Care360DashboardStyle.ink, Color(0xFF125C62)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.all(18),
            child: LayoutBuilder(builder: (context, constraints) {
              final showPhoto = constraints.maxWidth >= 288 &&
                  MediaQuery.textScalerOf(context).scale(16) <= 21;
              return Row(children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CARE360 PLUS', style: TextStyle(
                      color: Color(0xFFBDEAE0), letterSpacing: 1.1,
                      fontWeight: FontWeight.w800, fontSize: 12,
                    )),
                    const SizedBox(height: 8),
                    Text(care360NavigationText(context,
                      'plus_dashboard_title', 'Your care workspace'),
                      style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800,
                        fontSize: 24, height: 1.16,
                      )),
                    const SizedBox(height: 7),
                    Text(care360NavigationText(context,
                      'plus_dashboard_intro', 'Your clinical tools, in one place.'),
                      style: const TextStyle(
                        color: Color(0xFFE2F0EF), fontSize: 14, height: 1.4,
                      )),
                  ],
                )),
                if (showPhoto) ...[
                  const SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/care360_clinician_team.webp',
                      key: const Key('care360-plus-dashboard-photo'),
                      width: 80, height: 94, fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, __, ___) => const SizedBox(
                        width: 80, height: 94,
                        child: Icon(Icons.medical_services_outlined,
                          color: Colors.white, size: 32),
                      ),
                    ),
                  ),
                ],
              ]);
            }),
          ),
          const SizedBox(height: 18),
          Semantics(header: true, child: Text(
            care360NavigationText(context,
              'plus_dashboard_quick_actions', 'Quick actions'),
            style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.w800,
              color: Care360DashboardStyle.ink,
            ),
          )),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final width = constraints.maxWidth;
            final columns = scale > 1.5 || width < 300 ? 1 : width >= 720 ? 4 : 2;
            const gap = 10.0;
            final cardWidth = (width - gap * (columns - 1)) / columns;
            return Wrap(
              key: const Key('care360-plus-quick-actions'),
              spacing: gap, runSpacing: gap,
              children: _entries.map((entry) => SizedBox(
                width: cardWidth,
                child: Care360DashboardActionTile(
                  actionKey: Key('care360-plus-action-${entry.destination.name}'),
                  title: care360NavigationText(context, entry.labelKey, entry.label),
                  subtitle: care360NavigationText(context,
                    'plus_dashboard_${entry.destination.name}_description',
                    entry.description),
                  icon: entry.icon,
                  compact: columns == 1,
                  onTap: () => onOpen(entry.destination),
                ),
              )).toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _QuickAction {
  const _QuickAction(this.destination, this.labelKey, this.label,
    this.description, this.icon);

  final Care360ProfessionalDestination destination;
  final String labelKey;
  final String label;
  final String description;
  final IconData icon;
}
