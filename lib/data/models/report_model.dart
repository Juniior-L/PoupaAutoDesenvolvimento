class Report {
  String? id;
  final String? vehicleId;
  String period;
  double totalSpent;
  double costPerKm;

  Report({
    this.id,
    required this.vehicleId,
    required this.period,
    required this.totalSpent,
    required this.costPerKm,
  });

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'period': period,
      'totalSpent': totalSpent,
      'costPerKm': costPerKm,
    };
  }

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'],
      vehicleId: map['vehicleId'],
      period: map['period'] ?? '',
      totalSpent: map['totalSpent'] is double
          ? map['totalSpent']
          : double.tryParse(map['totalSpent'].toString()) ?? 0.0,
      costPerKm: map['costPerKm'] is double
          ? map['costPerKm']
          : double.tryParse(map['costPerKm'].toString()) ?? 0.0,
    );
  }
}
