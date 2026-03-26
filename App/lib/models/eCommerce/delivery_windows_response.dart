import 'delivery_window_slot.dart';

/// Response model for delivery windows API
class DeliveryWindowsResponse {
  final String date;
  final String dateFormatted;
  final List<DeliveryWindowSlot> windows;

  DeliveryWindowsResponse({
    required this.date,
    required this.dateFormatted,
    required this.windows,
  });

  factory DeliveryWindowsResponse.fromMap(Map<String, dynamic> map) {
    final windowsList = (map['windows'] as List<dynamic>?)
            ?.map((e) => DeliveryWindowSlot.fromMap(e as Map<String, dynamic>))
            .toList() ??
        [];

    return DeliveryWindowsResponse(
      date: map['date'] as String? ?? '',
      dateFormatted: map['date_formatted'] as String? ?? '',
      windows: windowsList,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'date_formatted': dateFormatted,
      'windows': windows.map((w) => w.toMap()).toList(),
    };
  }

  /// Returns list of available windows only
  List<DeliveryWindowSlot> get availableWindows =>
      windows.where((w) => w.isAvailable).toList();

  /// Check if there are any available windows
  bool get hasAvailableWindows => availableWindows.isNotEmpty;

  @override
  String toString() =>
      'DeliveryWindowsResponse(date: $date, windows: ${windows.length})';
}
