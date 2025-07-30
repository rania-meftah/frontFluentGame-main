class DomaineModel {
  final String id;
  final String name;
  final String image;
  final String languageId; // ✅ AJOUTÉ

  DomaineModel({
    required this.id,
    required this.name,
    required this.image,
    required this.languageId, // ✅ AJOUTÉ
  });

  factory DomaineModel.fromJson(Map<String, dynamic> json) {
    return DomaineModel(
      id: json['_id'],
      name: json['name'],
      image: json['image'] ?? "",
      languageId:
          json['language'] is Map<String, dynamic>
              ? json['language']['_id']
              : json['language'], // compatible dans les deux cas
    );
  }
}
