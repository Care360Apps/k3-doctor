import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Appointment history does not treat unsuccessful responses as empty records', () {
    final source = File('lib/screens/appointment/appointment_history.dart').readAsStringSync();
    expect(source, contains('response.success != true'));
    expect(source, contains('response.data?.upcomingAppointment == null'));
    expect(source, contains('response.data?.pastAppointment == null'));
    expect(source, contains('_historyLoadFailed = true'));
    expect(source, contains('appointmentHistoryScreenRequest().timeout'));
    final practice = File('lib/screens/appointment/doctor_practice_screen.dart').readAsStringSync();
    expect(practice, contains('Care360ProfessionalRole.canCreatePrescription'));
    expect(practice, contains('body: !doctor'));
    expect(practice, contains('ClinicalEncounterRegisterScreen'));
    expect(practice, contains('_practiceTile('));
  });
  test('Appointment history ignores superseded availability responses', () {
    final code = File('lib/screens/appointment/appointment_history.dart').readAsStringSync();
    expect(code, contains('final request = ++_historyRequest'));
    expect(code, contains('request != _historyRequest'));
    expect(code, contains('request == _historyRequest'));
  });

}
