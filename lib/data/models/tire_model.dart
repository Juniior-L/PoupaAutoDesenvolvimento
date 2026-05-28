class Tire {
  String? id;
  final String? vehicleId;
  double currentKilometers;
  String status;

  Tire({
    this.id,
    required this.vehicleId,
    required this.currentKilometers,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'currentKilometers': currentKilometers,
      'status': status,
    };
  }

  factory Tire.fromMap(Map<String, dynamic> map) {
    return Tire(
      id: map['id'],
      vehicleId: map['vehicleId'],
      currentKilometers: map['currentKilometers'] is double
          ? map['currentKilometers']
          : double.tryParse(map['currentKilometers'].toString()) ?? 0.0,
      status: map['status'] ?? '',
    );
  }
}
