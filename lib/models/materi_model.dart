class MateriModel {
  final String id;
  final String title;
  final String description;
  final String image;

  MateriModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
  });

  factory MateriModel.fromMap(String id, Map<String, dynamic> data) {
    return MateriModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      image: data['image'] ?? '',
    );
  }
}
