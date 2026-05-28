import 'package:flutter_test/flutter_test.dart';
import 'package:atividade_prova/data/models/refuel_model.dart';

void main() {
  group('Refuel Model Test', () {
    test('Should convert Refuel to Map correctly', () {
      final date = DateTime(2023, 10, 25);
      final refuel = Refuel(
        id: 'ref1',
        vehicleId: 'veh1',
        date: date,
        value: 150.0,
        liters: 30.0,
        kilometers: 10000.0,
        kmPerLiter: 12.5,
        costPerKm: 0.5,
        rating: 5,
      );

      final map = refuel.toMap();

      expect(map['vehicleId'], 'veh1');
      expect(map['date'], date.toIso8601String());
      expect(map['value'], 150.0);
      expect(map['liters'], 30.0);
      expect(map['kilometers'], 10000.0);
      expect(map['kmPerLiter'], 12.5);
      expect(map['costPerKm'], 0.5);
      expect(map['rating'], 5);
    });

    test('Should convert Map to Refuel correctly', () {
      final map = {
        'id': 'ref2',
        'vehicleId': 'veh2',
        'date': '2023-11-01T10:00:00.000',
        'value': 200.0,
        'liters': 40.0,
        'kilometers': 15000.0,
        'kmPerLiter': 10.0,
        'costPerKm': 0.6,
        'rating': 4,
      };

      final refuel = Refuel.fromMap(map);

      expect(refuel.id, 'ref2');
      expect(refuel.vehicleId, 'veh2');
      expect(refuel.date.year, 2023);
      expect(refuel.value, 200.0);
      expect(refuel.liters, 40.0);
      expect(refuel.kilometers, 15000.0);
      expect(refuel.kmPerLiter, 10.0);
      expect(refuel.costPerKm, 0.6);
      expect(refuel.rating, 4);
    });

    test('Should handle string values from Map gracefully', () {
      final map = {
        'value': '100.5',
        'liters': '20',
        'kilometers': '5000',
        'rating': '3',
      };

      final refuel = Refuel.fromMap(map);

      expect(refuel.value, 100.5);
      expect(refuel.liters, 20.0);
      expect(refuel.kilometers, 5000.0);
      expect(refuel.rating, 3);
    });
  });
}
