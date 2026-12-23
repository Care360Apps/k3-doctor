import 'package:intl/intl.dart';
import 'today_appointment.dart';

/// An unsuccessful or incomplete response is not an empty appointment list.
class VerifiedDashboardAppointments {
  final List<Today> today;
  final List<Tomorrow> tomorrow;
  final List<Upcoming> upcoming;

  VerifiedDashboardAppointments._(this.today, this.tomorrow, this.upcoming);

  factory VerifiedDashboardAppointments.fromResponse(TodayAppointment response) {
    final data = response.data;
    if (response.success != true || data?.today == null ||
        data?.tomorrow == null || data?.upcoming == null) {
      throw const FormatException('Appointment list could not be verified.');
    }
    final confirmed = data!;
    return VerifiedDashboardAppointments._(
      sorted<Today>(confirmed.today!, (a) => a.time),
      sorted<Tomorrow>(confirmed.tomorrow!, (a) => a.time),
      sorted<Upcoming>(confirmed.upcoming!, (a) => a.time),
    );
  }

  static List<T> sorted<T>(List<T> rows, String? Function(T) time) {
    int rank(T row) {
      final raw = time(row)?.trim();
      if (raw == null || raw.isEmpty) return 24 * 60;
      for (final format in [DateFormat('h:mm a', 'en_US'), DateFormat('HH:mm', 'en_US')]) {
        try {
          final parsed = format.parseStrict(raw.toUpperCase());
          return parsed.hour * 60 + parsed.minute;
        } catch (_) {}
      }
      return 24 * 60;
    }
    final indexed = rows.asMap().entries.toList();
    indexed.sort((a, b) {
      final order = rank(a.value).compareTo(rank(b.value));
      return order != 0 ? order : a.key.compareTo(b.key);
    });
    return indexed.map((e) => e.value).toList();
  }
}
