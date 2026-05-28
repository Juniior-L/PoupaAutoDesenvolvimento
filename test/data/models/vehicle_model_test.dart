import 'package:flutter_test/flutter_test.dart';
import 'package:atividade_prova/data/models/vehicle_model.dart';

void main() {
  group('Vehicle Model Test', () {
    test('Should convert Vehicle to Map correctly', () {
      // Arrange
      final vehicle = Vehicle(
        id: '123',
        brand: 'Toyota',
        model: 'Corolla',
        year: 2020,
        plate: 'ABC-1234',
        fipeValue: 85000.0,
      );

      // Act
      final map = vehicle.toMap();

      // Assert
      expect(map['brand'], 'Toyota');
      expect(map['model'], 'Corolla');
      expect(map['year'], 2020);
      expect(map['plate'], 'ABC-1234');
      expect(map['fipeValue'], 85000.0);
    });

    test('Should convert Map to Vehicle correctly', () {
      // Arrange
      final map = {
        'id': '123',
        'brand': 'Honda',
        'model': 'Civic',
        'year': 2021,
        'plate': 'XYZ-9876',
        'fipeValue': 95000.0,
      };

      // Act
      final vehicle = Vehicle.fromMap(map);

      // Assert
      expect(vehicle.id, '123');
      expect(vehicle.brand, 'Honda');
      expect(vehicle.model, 'Civic');
      expect(vehicle.year, 2021);
      expect(vehicle.plate, 'XYZ-9876');
      expect(vehicle.fipeValue, 95000.0);
    });

    test('Should handle string values for number fields gracefully when using fromMap', () {
      // Arrange
      final map = {
        'year': '2019',
        'fipeValue': '70000.50',
      };

      // Act
      final vehicle = Vehicle.fromMap(map);

      // Assert
      expect(vehicle.year, 2019);
      expect(vehicle.fipeValue, 70000.50);
    });
  });
}
