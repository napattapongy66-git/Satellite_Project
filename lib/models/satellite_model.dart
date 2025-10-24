class Satellite {
  final String id;
  String name;
  String noradId;
  String operatorName;
  String orbitType;
  String status;
  DateTime launchDate;
  String description;
  String imageUrl;

  Satellite({
    required this.id,
    required this.name,
    required this.noradId,
    required this.operatorName,
    required this.orbitType,
    required this.status,
    required this.launchDate,
    required this.description,
    required this.imageUrl,
  });

  factory Satellite.fromMap(Map<String, Object?> m) => Satellite(
        id: m['id'] as String,
        name: m['name'] as String,
        noradId: m['noradId'] as String,
        operatorName: m['operatorName'] as String,
        orbitType: m['orbitType'] as String,
        status: m['status'] as String,
        launchDate: DateTime.parse(m['launchDate'] as String),
        description: m['description'] as String,
        imageUrl: m['imageUrl'] as String,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'noradId': noradId,
        'operatorName': operatorName,
        'orbitType': orbitType,
        'status': status,
        'launchDate': launchDate.toIso8601String(),
        'description': description,
        'imageUrl': imageUrl,
      };
}
