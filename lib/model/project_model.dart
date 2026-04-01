// ProjectEntity — a named color-coded group for habits.

class ProjectModel {
  final String id;
  final String title;
  final String colorHex;

  const ProjectModel({
    required this.id,
    required this.title,
    required this.colorHex,
  });

  ProjectModel copyWith({String? title, String? colorHex}) {
    return ProjectModel(
      id: id,
      title: title ?? this.title,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'title': title, 'colorHex': colorHex};
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map['id'] as String,
      title: map['title'] as String,
      colorHex: map['colorHex'] as String,
    );
  }
}
