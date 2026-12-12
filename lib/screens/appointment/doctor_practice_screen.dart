import 'clinical_encounter_register.dart';
import 'critical_results_screen.dart';
import 'package:flutter/material.dart';
import '../../brand/care360_professional_role.dart';
import '../../localization/plus_navigation_labels.dart';
import '../../constant/preferences.dart';
import '../../constant/prefConstatnt.dart';
import '../setting/professional_availability.dart';

/// Doctor-only entry point into the existing practice and appointment workflows.
class DoctorPracticeScreen extends StatelessWidget {
  const DoctorPracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final doctor = Care360ProfessionalRole.canCreatePrescription(
      SharedPreferenceHelper.getString(Preferences.user_role),
    );
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F7),
      appBar: AppBar(title: Text(plusNavigationLabel(context, 'plus_medical_practice', 'My medical practice'))),
      body: !doctor
          ? const Center(child: Text('This workspace is available to doctors.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(colors: [Color(0xFF123E4D), Color(0xFF12666A)]),
                  ),
                  child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.medical_services_outlined, color: Color(0xFFBDEAE0), size: 32),
                    SizedBox(height: 12),
                    Text('Set up your practice', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                    SizedBox(height: 8),
                    Text('Keep your qualifications, services, consultation fees and practice details current. Set appointment times before accepting bookings.', style: TextStyle(color: Colors.white, height: 1.4)),
                  ]),
                ),
                const SizedBox(height: 16),
                _practiceTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Professional profile and practice'),
                  subtitle: const Text(
                    'Qualifications, expertise, services and fees',
                  ),
                  onTap: () => Navigator.pushNamed(context, 'profile'),
                ),
                _practiceTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Consultation schedule'),
                  subtitle: const Text('Set the times patients can book'),
                  onTap: () => Navigator.pushNamed(context, 'Schedule Timings'),
                ),
                _practiceTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Availability and service area'),
                  subtitle: const Text(
                    'Publish your current availability with your consent',
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfessionalAvailabilityScreen(),
                    ),
                  ),
                ),
                _practiceTile(
                  leading: const Icon(Icons.priority_high),
                  title: const Text('Critical result acknowledgements'),
                  subtitle: const Text(
                    'Review manually flagged results and record follow-up',
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const CriticalResultsScreen(),
                    ),
                  ),
                ),
                _practiceTile(
                  leading: const Icon(Icons.folder_shared_outlined),
                  title: const Text('Clinical encounter register'),
                  subtitle: const Text(
                    'Search assigned appointments and open allergies, vitals and requests',
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ClinicalEncounterRegisterScreen(),
                    ),
                  ),
                ),
                const Divider(),
                const Text(
                  'Manage a consultation',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Open the correct appointment, confirm the patient, review their history, record your findings, then prepare the prescription and follow-up plan. Clinical notes belong to an appointment.',
                ),
                _practiceTile(
                  leading: const Icon(Icons.assignment_outlined),
                  title: const Text('Appointments and clinical records'),
                  subtitle: const Text(
                    'Patient history, consultation notes and prescriptions',
                  ),
                  onTap: () =>
                      Navigator.pushNamed(context, 'AppointmentHistoryScreen'),
                ),
                _practiceTile(
                  leading: const Icon(Icons.chat_bubble_outline),
                  title: const Text('Patient messages'),
                  subtitle: const Text('Open existing care conversations'),
                  onTap: () => Navigator.pushNamed(context, 'ChatHome'),
                ),
              ],
            ),
    );
  }

  Widget _practiceTile({
    required Widget leading,
    required Widget title,
    required Widget subtitle,
    required VoidCallback onTap,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Card(
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFDCE8E6)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        iconColor: const Color(0xFF087D76),
        textColor: const Color(0xFF123E4D),
        leading: leading,
        title: title,
        subtitle: subtitle,
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    ),
  );

}
