class Receipt {
  String? id;
  final String? refuelId;
  String imageUrl;
  DateTime uploadDate;

  Receipt({
    this.id,
    required this.refuelId,
    required this.imageUrl,
    required this.uploadDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'refuelId': refuelId,
      'imageUrl': imageUrl,
      'uploadDate': uploadDate.toIso8601String(),
    };
  }

  factory Receipt.fromMap(Map<String, dynamic> map) {
    return Receipt(
      id: map['id'],
      refuelId: map['refuelId'],
      imageUrl: map['imageUrl'] ?? '',
      uploadDate: DateTime.tryParse(map['uploadDate'] ?? '') ?? DateTime.now(),
    );
  }
}
