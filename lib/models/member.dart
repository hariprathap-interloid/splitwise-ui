class Member {
  final String id;
  final String name;
  final String email;
  final int colorValue;
  final bool isCurrentUser;

  const Member({
    required this.id,
    required this.name,
    this.email = '',
    this.colorValue = 0xFF1CC29F,
    this.isCurrentUser = false,
  });

  Member copyWith({
    String? id,
    String? name,
    String? email,
    int? colorValue,
    bool? isCurrentUser,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      colorValue: colorValue ?? this.colorValue,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'colorValue': colorValue,
      'isCurrentUser': isCurrentUser,
    };
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Friend',
      email: map['email'] as String? ?? '',
      colorValue: map['colorValue'] as int? ?? 0xFF1CC29F,
      isCurrentUser: map['isCurrentUser'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Member && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
