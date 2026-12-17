import 'package:flutter_test/flutter_test.dart';
import 'package:grubpac_driver/data/mock/mock_data_provider.dart';
import 'package:grubpac_driver/screens/settings_section/box_management/model/box_info.dart';

void main() {
  test('medical demo details and health expose selected box temperatures', () {
    final list = MockDataProvider.getMockResponse('/boxes', 'GET')!;
    expect(list.body['data'], hasLength(2));

    for (final (id, first, second) in [
      ('GP-MED-BOX-001', 4, -18),
      ('GP-MED-BOX-002', 6, null),
    ]) {
      for (final path in ['/boxes/$id', '/simulator/boxes/$id/health']) {
        final response = MockDataProvider.getMockResponse(path, 'GET')!;
        expect(response.statusCode, 200);
        final box = BoxInfo.fromJson(response.body['data']);
        expect(box.id, id);
        expect(box.zone1Temp, first);
        expect(box.zone2Temp, second);
        expect(box.settings?.zone1Temp, first);
        expect(box.settings?.zone2Temp, second);
      }
    }
    expect(MockDataProvider.getMockResponse('/boxes/missing', 'GET')!.statusCode,
        404);
  });

  test('demo connection, lock and settings survive all box reads', () {
    const id = 'GP-MED-BOX-001';
    const boxPath = '/boxes/' + id;
    const healthPath = '/simulator/boxes/' + id + '/health';
    addTearDown(() => MockDataProvider.getMockResponse('/auth/logout', 'POST'));
    BoxInfo read(String path) {
      return BoxInfo.fromJson(MockDataProvider.getMockResponse(path, 'GET')!.body['data']);
    }

    MockDataProvider.getMockResponse(boxPath + '/connection', 'DELETE');
    expect(read(boxPath).isConnected, isFalse);
    expect(read(healthPath).isConnected, isFalse);
    MockDataProvider.getMockResponse(boxPath + '/connection', 'POST');
    expect(read(healthPath).isConnected, isTrue);

    MockDataProvider.getMockResponse('/grublock/lock', 'PATCH', body: {'ids': [id]});
    expect(read(boxPath).isLocked, isTrue);
    MockDataProvider.getMockResponse('/grublock/emergency_unlock', 'PATCH', body: {'ids': [id]});
    expect(read(healthPath).isLocked, isFalse);

    MockDataProvider.getMockResponse(boxPath + '/settings', 'PATCH', body: {
      'is_dual_zone': false,
      'zone_1_status': false,
      'zone_2_status': true,
    });
    expect(read(healthPath).settings?.isDualZone, isFalse);
    expect(read(boxPath).settings?.zone1Status, isFalse);
    expect(read(boxPath).settings?.zone2Status, isTrue);
    expect(read(boxPath).memoryCardUsagePercent, 29);
    expect(BoxInfo(id: 'ratio', boxDisplayId: '', memoryCardUsed: .8).memoryCardUsagePercent, 80);
    expect(BoxInfo(id: 'limit', boxDisplayId: '', memoryCardUsed: 120).memoryCardUsagePercent, 100);
  });
}
