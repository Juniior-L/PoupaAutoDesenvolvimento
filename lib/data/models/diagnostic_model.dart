class Diagnostic {
  String? id;
  final String? vehicleId;
  String symptom;
  String cause;
  String severity;

  Diagnostic({
    this.id,
    required this.vehicleId,
    required this.symptom,
    required this.cause,
    required this.severity,
  });

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'symptom': symptom,
      'cause': cause,
      'severity': severity,
    };
  }

  factory Diagnostic.fromMap(Map<String, dynamic> map) {
    return Diagnostic(
      id: map['id'],
      vehicleId: map['vehicleId'],
      symptom: map['symptom'] ?? '',
      cause: map['cause'] ?? '',
      severity: map['severity'] ?? '',
    );
  }
}
