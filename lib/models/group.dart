enum GroupCategory {
  trip,
  home,
  couple,
  event,
  other;

  String get displayName {
    switch (this) {
      case GroupCategory.trip:
        return 'Trip';
      case GroupCategory.home:
        return 'Home / Rent';
      case GroupCategory.couple:
        return 'Couple';
      case GroupCategory.event:
        return 'Event';
      case GroupCategory.other:
        return 'Other';
    }
  }

  static GroupCategory fromString(String? val) {
    return GroupCategory.values.firstWhere(
      (e) => e.name.toLowerCase() == (val ?? '').toLowerCase(),
      orElse: () => GroupCategory.other,
    );
  }
}

class Group {
  final String id;
  final String name;
  final GroupCategory category;
  final List<String> memberIds;
  final DateTime createdAt;

  const Group({
    required this.id,
    required this.name,
    this.category = GroupCategory.other,
    required this.memberIds,
    required this.createdAt,
  });

  Group copyWith({
    String? id,
    String? name,
    GroupCategory? category,
    List<String>? memberIds,
    DateTime? createdAt,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      memberIds: memberIds ?? this.memberIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'memberIds': memberIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Group.fromMap(Map<String, dynamic> map) {
    return Group(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Untitled Group',
      category: GroupCategory.fromString(map['category'] as String?),
      memberIds: (map['memberIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Group && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
