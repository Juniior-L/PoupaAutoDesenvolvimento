import 'package:atividade_prova/utils/parse_utils.dart';

class Refuel {
  String? id;
  final String? vehicleId;
  DateTime date;
  double value;
  double liters;
  double kilometers;
  double kmPerLiter;
  double costPerKm;
  int rating;

  Refuel({
    this.id,
    required this.vehicleId,
    required this.date,
    required this.value,
    required this.liters,
    required this.kilometers,
    required this.kmPerLiter,
    required this.costPerKm,
    required this.rating,
  });

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'date': date.toIso8601String(),
      'value': value,
      'liters': liters,
      'kilometers': kilometers,
      'kmPerLiter': kmPerLiter,
      'costPerKm': costPerKm,
      'rating': rating,
    };
  }

  factory Refuel.fromMap(Map<String, dynamic> map) {
    return Refuel(
      id: map['id'],
      vehicleId: map['vehicleId'],
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      value: parseDouble(map['value']),
      liters: parseDouble(map['liters']),
      kilometers: parseDouble(map['kilometers']),
      kmPerLiter: parseDouble(map['kmPerLiter']),
      costPerKm: parseDouble(map['costPerKm']),
      rating: map['rating'] is int
          ? map['rating']
          : int.tryParse(map['rating'].toString()) ?? 0,
    );
  }
}
