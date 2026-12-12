class Brand {
  const Brand({this.id, required this.name});

  final int? id;
  final String name;

  Brand copyWith({int? id, String? name}) {
    return Brand(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
      other is Brand && other.id == id && other.name == name;
  }

  @override
  int get hashCode => Object.hash(id, name);
}