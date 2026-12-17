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
}
