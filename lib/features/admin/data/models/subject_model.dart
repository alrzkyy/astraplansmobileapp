// Subject model - converted from Hive to plain Dart class for Supabase

class SubjectModel {
  final String? id;
  final String name;
  final String description;
  final String icon;

  SubjectModel({
    this.id,
    required this.name,
    required this.description,
    required this.icon,
  });

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'description': description,
    'icon': icon,
  };

  factory SubjectModel.fromJson(Map<String, dynamic> json) => SubjectModel(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    icon: json['icon'],
  );
}
