import 'package:flutter_test/flutter_test.dart';
import 'package:msl_cricket/services/cloud_service.dart';

void main() {
  test('readAll returns empty when Firebase is not initialized', () async {
    final service = CloudService();

    expect(await service.readAll('teams'), isEmpty);
  });

  test('write and delete are no-ops without Firebase', () {
    final service = CloudService();
    // Must not throw even though no Firebase app exists.
    service.write('teams', 'team-1', '{"id":"team-1"}');
    service.delete('teams', 'team-1');
  });
}
