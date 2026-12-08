import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/discovery/mdns_discovery.dart';

void main() {
  test('parses mDNS TXT records', () {
    final values = parseTxtRecords(
      'sid=srv_ab12cd34\nname=host\nschema=2\ntls=1\nfp=abcdef\n',
    );

    expect(values['sid'], 'srv_ab12cd34');
    expect(values['name'], 'host');
    expect(values['schema'], '2');
    expect(values['tls'], '1');
    expect(values['fp'], 'abcdef');
  });

  test('ignores empty and malformed lines', () {
    final values = parseTxtRecords('\nbroken\n=value\nkey=\n');

    expect(values, {'key': ''});
  });
}
