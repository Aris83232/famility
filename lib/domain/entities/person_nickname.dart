class PersonNickname {
  final String id;
  final String personId;
  final String nickname;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PersonNickname({
    required this.id,
    required this.personId,
    required this.nickname,
    required this.createdAt,
    required this.updatedAt,
  });

  PersonNickname copyWith({String? nickname, DateTime? updatedAt}) {
    return PersonNickname(
      id: id,
      personId: personId,
      nickname: nickname ?? this.nickname,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PersonNickname && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
