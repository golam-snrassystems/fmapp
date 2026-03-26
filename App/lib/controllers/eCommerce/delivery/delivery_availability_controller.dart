import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider to track if delivery is available to the current location
/// Based on whether shops are available
final deliveryAvailabilityProvider = StateNotifierProvider<DeliveryAvailabilityController, DeliveryAvailabilityState>((ref) {
  return DeliveryAvailabilityController();
});

class DeliveryAvailabilityState {
  final bool isAvailable;
  final bool isChecking;
  final String? message;

  DeliveryAvailabilityState({
    required this.isAvailable,
    this.isChecking = false,
    this.message,
  });

  DeliveryAvailabilityState copyWith({
    bool? isAvailable,
    bool? isChecking,
    String? message,
  }) {
    return DeliveryAvailabilityState(
      isAvailable: isAvailable ?? this.isAvailable,
      isChecking: isChecking ?? this.isChecking,
      message: message ?? this.message,
    );
  }
}

class DeliveryAvailabilityController extends StateNotifier<DeliveryAvailabilityState> {
  DeliveryAvailabilityController() 
      : super(DeliveryAvailabilityState(isAvailable: true, isChecking: false));

  void setChecking(bool isChecking) {
    state = state.copyWith(isChecking: isChecking);
  }

  void setAvailability({
    required bool isAvailable,
    String? message,
  }) {
    state = DeliveryAvailabilityState(
      isAvailable: isAvailable,
      isChecking: false,
      message: message,
    );
  }

  void reset() {
    state = DeliveryAvailabilityState(isAvailable: true, isChecking: false);
  }
}
