import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:atividade_prova/data/repositories/vehicle_dao.dart';
import 'package:atividade_prova/data/models/vehicle_model.dart';
import 'vehicle_dao_test.mocks.dart';

@GenerateMocks([VehicleDao])
void main() {
  group('Vehicle DAO Mock Test', () {
    late MockVehicleDao mockDao;

    setUp(() {
      mockDao = MockVehicleDao();
    });

    test('Should return a list of vehicles when show() is called', () async {
      final fakeVehicles = [
        Vehicle(
            id: '1',
            brand: 'Ford',
            model: 'Ka',
            year: 2018,
            plate: 'AAA-1111',
            fipeValue: 35000),
        Vehicle(
            id: '2',
            brand: 'Fiat',
            model: 'Uno',
            year: 2015,
            plate: 'BBB-2222',
            fipeValue: 20000),
      ];

      when(mockDao.show()).thenAnswer((_) async => fakeVehicles);

      final result = await mockDao.show();

      expect(result.length, 2);
      expect(result[0].brand, 'Ford');
      verify(mockDao.show()).called(1);
    });

    test('Should call save() with correct parameters', () async {
      final newVehicle = Vehicle(
          brand: 'VW',
          model: 'Gol',
          year: 2022,
          plate: 'CCC-3333',
          fipeValue: 60000);
      when(mockDao.save(newVehicle)).thenAnswer((_) async => Future.value());

      await mockDao.save(newVehicle);

      verify(mockDao.save(newVehicle)).called(1);
    });
  });
}
