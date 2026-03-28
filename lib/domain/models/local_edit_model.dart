class LocalEditModel {
  final String? name;
  final String? status;
  final String? species;
  final String? type;
  final String? gender;
  final String? originName;
  final String? locationName;

  LocalEditModel({
    this.name,
    this.status,
    this.species,
    this.type,
    this.gender,
    this.originName,
    this.locationName,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'status': status,
      'species': species,
      'type': type,
      'gender': gender,
      'originName': originName,
      'locationName': locationName,
    };
  }

  factory LocalEditModel.fromMap(Map<String, dynamic> map) {
    return LocalEditModel(
      name: map['name'],
      status: map['status'],
      species: map['species'],
      type: map['type'],
      gender: map['gender'],
      originName: map['originName'],
      locationName: map['locationName'],
    );
  }
}
