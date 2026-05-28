class Alert {
  String? id;
  final String? vehicleId;
  String type;
  String message;
  DateTime date;
  String status;

  Alert({
    this.id,
    required this.vehicleId,
    required this.type,
    required this.message,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'type': type,
      'message': message,
      'date': date.toIso8601String(),
      'status': status,
    };
  }

  factory Alert.fromMap(Map<String, dynamic> map) {
    return Alert(
      id: map['id'],
      vehicleId: map['vehicleId'],
      type: map['type'] ?? '',
      message: map['message'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      status: map['status'] ?? '',
    );
  }
}
