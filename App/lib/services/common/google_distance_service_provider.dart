import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/utils/api_client.dart';
import 'package:fishmongers/services/common/google_distance_service.dart';

final googleDistanceServiceProvider = Provider<GoogleDistanceService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return GoogleDistanceService(apiClient);
});
