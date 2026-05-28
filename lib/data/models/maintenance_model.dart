class Maintenance {
  String? id;
  final String? vehicleId;
  final String? tireId;
  String type;
  DateTime date;
  double kilometers;
  double cost;

  Maintenance({
    this.id,
    required this.vehicleId,
    this.tireId,
    required this.type,
    required this.date,
    required this.kilometers,
    required this.cost,
  });

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'tireId': tireId,
      'type': type,
      'date': date.toIso8601String(),
      'kilometers': kilometers,
      'cost': cost,
    };
  }

  factory Maintenance.fromMap(Map<String, dynamic> map) {
    return Maintenance(
      id: map['id'],
      vehicleId: map['vehicleId'],
      tireId: map['tireId'],
      type: map['type'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      kilometers: map['kilometers'] is double
          ? map['kilometers']
          : double.tryParse(map['kilometers'].toString()) ?? 0.0,
      cost: map['cost'] is double
          ? map['cost']
          : double.tryParse(map['cost'].toString()) ?? 0.0,
    );
  }
}
