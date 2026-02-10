/// Model for a delivery window slot
class DeliveryWindowSlot {
  final int id;
  final String slotName;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  DeliveryWindowSlot({
    required this.id,
    required this.slotName,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  factory DeliveryWindowSlot.fromMap(Map<String, dynamic> map) {
    return DeliveryWindowSlot(
      id: map['id'] as int,
      slotName: map['slot_name'] as String? ?? '',
      startTime: map['start_time'] as String? ?? '',
      endTime: map['end_time'] as String? ?? '',
      isAvailable: map['is_available'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'slot_name': slotName,
      'start_time': startTime,
      'end_time': endTime,
      'is_available': isAvailable,
    };
  }

  /// Returns the display string for this slot
  String get displayName => '$startTime - $endTime';

  @override
  String toString() => 'DeliveryWindowSlot(id: $id, slotName: $slotName)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeliveryWindowSlot && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
