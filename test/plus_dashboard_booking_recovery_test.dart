import 'dart:io';
import 'package:doctro/model/today_appointment.dart';
import 'package:doctro/model/verified_dashboard_appointments.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Rejected or partial booking response is not an empty list', () {
    final empty = Data(today: [], tomorrow: [], upcoming: []);
    expect(() => VerifiedDashboardAppointments.fromResponse(TodayAppointment(success: false, data: empty)), throwsFormatException);
    expect(() => VerifiedDashboardAppointments.fromResponse(TodayAppointment(success: true)), throwsFormatException);
    expect(() => VerifiedDashboardAppointments.fromResponse(TodayAppointment(success: true, data: Data(today: [], tomorrow: []))), throwsFormatException);
    final verified = VerifiedDashboardAppointments.fromResponse(TodayAppointment(success: true, data: empty));
    expect(verified.today, isEmpty);
    expect(verified.tomorrow, isEmpty);
    expect(verified.upcoming, isEmpty);
  });
  test('Missing or malformed appointment times preserve rows and stable order', () {
    final input = [Today(time: null), Today(time: '3:00 PM'), Today(time: 'bad'), Today(time: '9:00 AM'), Today(time: '14:00')];
    final sorted = VerifiedDashboardAppointments.sorted<Today>(input, (row) => row.time);
    expect(sorted.map((row) => row.time), ['9:00 AM', '14:00', '3:00 PM', null, 'bad']);
    expect(input.first.time, isNull);
  });
  test('Dashboard only commits confirmed latest response and shows retry on failure', () {
    final code = File('lib/screens/home page/login_home.dart').readAsStringSync();
    final fetch = code.split('Future<BaseModel<TodayAppointment>> todayAppointmentsFunction()')[1].split('Future<void> logoutUser()')[0];
    expect(fetch, contains('VerifiedDashboardAppointments.fromResponse(response)'));
    expect(fetch, contains('request == _todayRequest'));
    expect(fetch, contains('request == _historyRequest'));
    expect(fetch, isNot(contains('todayAppointments.clear()')));
    expect(fetch, contains('response.success != true || response.data?.upcomingAppointment == null'));
    expect(code, contains('_todayVerified && _historyVerified && !_todayLoading && !_historyLoading'));
    expect(code, contains('plus_finance_retry'));
  });
}
