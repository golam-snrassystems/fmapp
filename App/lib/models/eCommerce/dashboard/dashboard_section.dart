import 'dart:convert';

class DashboardSection {
  final String type;
  final int? id;
  final Map<String, dynamic>? metadata;

  DashboardSection({
    required this.type,
    this.id,
    this.metadata,
  });

  DashboardSection copyWith({
    String? type,
    int? id,
    Map<String, dynamic>? metadata,
  }) {
    return DashboardSection(
      type: type ?? this.type,
      id: id ?? this.id,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'type': type,
      if (id != null) 'id': id,
      if (metadata != null) 'metadata': metadata,
    };
  }

  factory DashboardSection.fromMap(Map<String, dynamic> map) {
    return DashboardSection(
      type: map['type'] as String,
      id: map['id']?.toInt(),
      metadata: map['metadata'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(map['metadata'] as Map)
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory DashboardSection.fromJson(String source) =>
      DashboardSection.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'DashboardSection(type: $type, id: $id, metadata: $metadata)';

  @override
  bool operator ==(covariant DashboardSection other) {
    if (identical(this, other)) return true;
  
    return other.type == type &&
      other.id == id;
  }

  @override
  int get hashCode => type.hashCode ^ id.hashCode;
}
