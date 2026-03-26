import 'dart:convert';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

class RunningFlashSale {
  int? id;
  String? name;
  String? thumbnail;
  String? startDate;
  String? endDate;
  String? startTime;
  String? endTime;
  List<ProductVariant>? variants; // Now properly typed

  RunningFlashSale({
    this.id,
    this.name,
    this.thumbnail,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.variants,
  });

  factory RunningFlashSale.fromMap(Map<String, dynamic> data) {
    return RunningFlashSale(
      id: data['id'] as int?,
      name: data['name'] as String?,
      thumbnail: data['thumbnail'] as String?,
      startDate: data['start_date'] as String?,
      endDate: data['end_date'] as String?,
      startTime: data['start_time'] as String?,
      endTime: data['end_time'] as String?,
      variants: data['variants'] != null
          ? (data['variants'] as List<dynamic>)
              .map((v) => ProductVariant.fromMap(v as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'thumbnail': thumbnail,
        'start_date': startDate,
        'end_date': endDate,
        'start_time': startTime,
        'end_time': endTime,
        'variants': variants?.map((v) => v.toMap()).toList(),
      };

  /// Parse the start and end date+time into DateTime for countdown
  DateTime? get endDateTime {
    if (endDate == null) return null;
    try {
      return DateTime.parse(endDate!);
    } catch (e) {
      return null;
    }
  }

  DateTime? get startDateTime {
    if (startDate == null) return null;
    try {
      return DateTime.parse(startDate!);
    } catch (e) {
      return null;
    }
  }

  /// Check if flash sale is currently active
  bool get isActive {
    final now = DateTime.now();
    final start = startDateTime;
    final end = endDateTime;
    if (start == null || end == null) return false;
    return now.isAfter(start) && now.isBefore(end);
  }

  /// `dart:convert`
  ///
  /// Parses the string and returns the resulting Json object as [RunningFlashSale].
  factory RunningFlashSale.fromJson(String data) {
    return RunningFlashSale.fromMap(json.decode(data) as Map<String, dynamic>);
  }

  /// `dart:convert`
  ///
  /// Converts [RunningFlashSale] to a JSON string.
  String toJson() => json.encode(toMap());
}
