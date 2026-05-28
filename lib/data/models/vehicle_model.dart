class Vehicle {
  String? id;
  String brand;
  String model;
  int year;
  String plate;
  double fipeValue;

  Vehicle({
    this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.plate,
    required this.fipeValue,
  });

  Map<String, dynamic> toMap() {
    return {
      'brand': brand,
      'model': model,
      'year': year,
      'plate': plate,
      'fipeValue': fipeValue,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'],
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      year: map['year'] is int ? map['year'] : int.tryParse(map['year'].toString()) ?? 0,
      plate: map['plate'] ?? '',
      fipeValue: map['fipeValue'] is double
          ? map['fipeValue']
          : double.tryParse(map['fipeValue'].toString()) ?? 0.0,
    );
  }
}
