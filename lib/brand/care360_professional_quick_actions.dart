import 'package:flutter/material.dart';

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

  static const _navy = Color(0xFF123E4D);
  static const _teal = Color(0xFF087D76);
  static const _entries = <_QuickAction>[
    _QuickAction(Care360ProfessionalDestination.appointments,
        'Appointments', Icons.calendar_month_outlined),
    _QuickAction(Care360ProfessionalDestination.schedule,
        'Schedule', Icons.access_time_rounded),
    _QuickAction(Care360ProfessionalDestination.notes,
        'Clinical notes', Icons.description_outlined),
    _QuickAction(Care360ProfessionalDestination.messages,
        'Messages', Icons.chat_bubble_outline_rounded),
  ];

  String _description(Care360ProfessionalDestination destination) {
    switch (destination) {
      case Care360ProfessionalDestination.appointments: return 'Review consultations';
      case Care360ProfessionalDestination.schedule: return 'Manage availability';
      case Care360ProfessionalDestination.notes: return 'Open your clinical workspace';
      case Care360ProfessionalDestination.messages: return 'Open conversations';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const Key('care360-plus-dashboard-hero'),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [_navy, Color(0xFF12666A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CARE360 PLUS',
                        style: TextStyle(
                          color: Color(0xFFBCECE5),
                          letterSpacing: 1.25,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Your care workspace',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Your clinical tools, in one place.',
                        style: TextStyle(color: Color(0xFFE3F1EF), fontSize: 14),
                      ),
                    ],
                  ),
                ),
                if (MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(16) <= 24) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/care360_clinician_team.webp',
                    key: const Key('care360-plus-dashboard-photo'),
                    width: 88,
                    height: 102,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const SizedBox(
                      width: 88,
                      height: 102,
                      child: Icon(Icons.medical_services_outlined,
                          color: Colors.white, size: 34),
                    ),
                  ),
                ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Quick actions',
            style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w800, color: _navy,
            ),
          ),
          const SizedBox(height: 11),
          LayoutBuilder(builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final width = constraints.maxWidth;
            final columns = scale > 1.5 || width < 300 ? 1 : width >= 720 ? 4 : 2;
            const gap = 12.0;
            final cardWidth = (width - gap * (columns - 1)) / columns;
            return Wrap(
              key: const Key('care360-plus-quick-actions'),
              spacing: gap, runSpacing: gap,
              children: _entries.map((entry) => SizedBox(
                width: cardWidth,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Key('care360-plus-action-'+entry.destination.name),
                    onTap: () => onOpen(entry.destination),
                    child: Ink(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFDCE8E6)),
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [Colors.white, Color(0xFFF3F9F8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                width: 44, height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDDF2EC),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(entry.icon, color: _teal, size: 24),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_forward_rounded, size: 18, color: _teal),
                            ]),
                            const SizedBox(height: 14),
                            Text(entry.label, style: const TextStyle(
                              color: _navy, fontWeight: FontWeight.w800,
                              fontSize: 16, height: 1.25,
                            )),
                            const SizedBox(height: 5),
                            Text(_description(entry.destination), style: const TextStyle(
                              color: Color(0xFF405E66), fontSize: 13, height: 1.35,
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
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
  const _QuickAction(this.destination, this.label, this.icon);

  final Care360ProfessionalDestination destination;
  final String label;
  final IconData icon;
}
