import 'package:flutter_test/flutter_test.dart';
import 'package:link_mita/core/data/models/appointment_models.dart';
import 'package:link_mita/core/data/models/domain_response_model.dart';

void main() {
  group('AppointmentModel', () {
    test('parses status string into a list', () {
      final model = AppointmentModel.fromJson({
        'id': '1',
        'profiles_id': 'p1',
        'user_fullname': 'علی احمدی',
        'user_phone': '09120000000',
        'appointment_date_only': '1403-01-01',
        'appointment_time_start': '10:00',
        'appointment_time_end': '11:00',
        'service_duration': 60,
        'status': 'registered',
      });

      expect(model.status, ['registered']);
    });

    test('parses status list as-is', () {
      final model = AppointmentModel.fromJson({
        'id': '2',
        'status': ['registered', 'confirmed'],
      });

      expect(model.status, ['registered', 'confirmed']);
    });

    test('defaults missing status to an empty list', () {
      final model = AppointmentModel.fromJson({'id': '3'});

      expect(model.status, isEmpty);
    });

    test('round-trips through json', () {
      final original = AppointmentModel(
        id: '4',
        profileId: 'p1',
        userFullname: 'علی احمدی',
        userPhone: '09120000000',
        appointmentDateOnly: '1403-01-01',
        appointmentTimeStart: '10:00',
        appointmentTimeEnd: '11:00',
        serviceDuration: 60,
        status: ['registered'],
      );

      final decoded = AppointmentModel.fromJson(original.toJson());

      expect(decoded.id, '4');
      expect(decoded.userFullname, 'علی احمدی');
      expect(decoded.serviceDuration, 60);
      expect(decoded.status, ['registered']);
    });
  });

  group('DomainResponseModel', () {
    test('exposes its fields', () {
      const model = DomainResponseModel(
        type: 'domain',
        value: 'example.com',
        data: {},
        statusCode: 200,
        isSuccess: true,
      );

      expect(model.type, 'domain');
      expect(model.value, 'example.com');
      expect(model.statusCode, 200);
      expect(model.isSuccess, isTrue);
    });
  });
}
