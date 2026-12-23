import 'dart:io';
import 'package:doctro/model/appointment_status_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Appointment mutation is single-flight and requires confirmed success', () {
    final gate = AppointmentStatusGate();
    expect(gate.begin(null, 'approve'), isFalse);
    expect(gate.begin('pending', 'complete'), isFalse);
    expect(gate.begin('pending', 'approve'), isTrue);
    expect(gate.isPending, isTrue);
    expect(gate.begin('pending', 'cancel'), isFalse);
    expect(gate.confirmed(false), isNull);
    expect(gate.confirmed(null), isNull);
    expect(gate.confirmed(true), 'approve');
    gate.finish();
    expect(gate.isPending, isFalse);
    expect(gate.confirmed(true), isNull);
    expect(gate.begin('approved', 'complete'), isTrue);
    expect(gate.confirmed(true), 'complete');
    gate.finish();
    expect(gate.begin('complete', 'cancel'), isFalse);
    expect(gate.begin('pending', 'cancel'), isTrue);
    expect(gate.confirmed(true), 'cancel');
    gate.finish();
  });

  test('Appointment screen checks server confirmation and reloads uncertain state', () {
    final source = File('lib/screens/home page/patient_information.dart').readAsStringSync();
    final change = source.split('Future<BaseModel<DoctorStatusChange>> statusChangeRequest')[1].split('Future<BaseModel<AllMedicines>>')[0];
    expect(change, contains('_statusGate.begin(appointmentStatus, status)'));
    expect(change, contains('_statusGate.confirmed(response.success)'));
    expect(change, contains('if (confirmed != null) appointmentStatus = confirmed;'));
    expect(change, contains('appointmentDetail = appointmentDetails();'));
    expect(change, contains('_statusGate.finish()'));
    expect(change, isNot(contains('response.msg')));
    expect(source, contains('if (response.success != true || response.data == null)'));
    expect(source, contains('if (!_appointmentDetailsVerified)'));
  });

  test('Decline never constructs a call and Agora refuses an ended call', () {
    final call = File('lib/screens/videoCall/video_Call.dart').readAsStringSync();
    final init = call.split('void initState()')[1].split('Offset offset')[0];
    expect(init.indexOf('if (widget.callEnd)'), lessThan(init.indexOf('_startAppointmentSession()')));
    expect(call, contains('if (widget.callEnd || !mounted || _isDisposed || _isEnding) return;'));
    final home = File('lib/screens/home page/login_home.dart').readAsStringSync();
    final decline = home.split('event.result.actionId == "decline"')[1].split('event.result.actionId == "accept"')[0];
    expect(decline, contains('return;'));
    expect(decline, isNot(contains('VideoCall(')));
    final phone = File('lib/screens/videoCall/PhoneScreen.dart').readAsStringSync();
    expect(phone, isNot(contains('callEnd: true')));
    expect(phone, contains('Navigator.of(context).maybePop()'));
    expect(call, contains('if (_engine == null && mounted)'));
  });
}
