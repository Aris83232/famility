class Family {
  final String id;
  final String? name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Family({
    required this.id,
    this.name,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Family copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearName = false,
    bool clearDeletedAt = false,
  }) {
    return Family(
      id: id ?? this.id,
      name: clearName ? null : (name ?? this.name),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt
          ? null
          : (deletedAt ?? this.deletedAt),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Family && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Family('
        'id: $id, '
        'name: $name, '
        'createdAt: $createdAt, '
        'updatedAt: $updatedAt, '
        'deletedAt: $deletedAt)';
  }
}