import 'package:doctro/workforce/workforce_notice_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const approved =
      'https://medic.care360hms.com/workforce-privacy.html';

  test('The exact approved production notice and existing Care360 URLs pass', () {
    expect(WorkforceNoticeGate.approvedUrl(approved), Uri.parse(approved));
    expect(
      WorkforceNoticeGate.approvedUrl('https://care360apps.com/privacy/workforce'),
      isNotNull,
    );
    expect(
      WorkforceNoticeGate.approvedUrl('https://privacy.care360apps.com/workforce'),
      isNotNull,
    );
  });

  test('Other medic URLs, credentials, unsafe schemes and lookalikes fail closed',
      () {
    for (final url in <String>[
      'https://medic.care360hms.com',
      'https://medic.care360hms.com/',
      'https://medic.care360hms.com/another-notice.html',
      'https://medic.care360hms.com/workforce-privacy.html/',
      'http://medic.care360hms.com/workforce-privacy.html',
      'https://care360hms.com/workforce-privacy.html',
      'https://other.care360hms.com/workforce-privacy.html',
      'https://medic.care360hms.com.invalid/workforce-privacy.html',
      'https://medic.care360hms.com@evil.example/workforce-privacy.html',
      'https://name:pass@medic.care360hms.com/workforce-privacy.html',
      'https://medic.care360hms.com:444/workforce-privacy.html',
      'https://medic.care360hms.com:443/workforce-privacy.html',
      'https://medic.care360hms.com/workforce-privacy.html?token=foo',
      'https://medic.care360hms.com/workforce-privacy.html#accept',
      'https://medic.care360hms.com/workforce-privacy.html?',
      'https://medic.care360hms.com/workforce-privacy.html#',
      'https://medic.care360hms.com/%77orkforce-privacy.html',
      'https://medic.care360hms.com/other/../workforce-privacy.html',
      'https://MEDIC.care360hms.com/workforce-privacy.html',
      'https://care360apps.com.evil.test/workforce-privacy.html',
    ]) {
      expect(WorkforceNoticeGate.approvedUrl(url), isNull, reason: url);
    }
  });
}
