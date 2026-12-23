/// UI-level single-flight guard; server authorization remains authoritative.
class AppointmentStatusGate {
  String? _requested;
  bool get isPending => _requested != null;

  bool begin(String? current, String target) {
    if (isPending) return false;
    final state = (current ?? '').trim().toLowerCase();
    final allowed = (state == 'pending' && (target == 'approve' || target == 'cancel')) ||
        ((state == 'approve' || state == 'approved') && target == 'complete');
    if (!allowed) return false;
    _requested = target;
    return true;
  }

  String? confirmed(bool? success) => success == true ? _requested : null;
  void finish() => _requested = null;
}
