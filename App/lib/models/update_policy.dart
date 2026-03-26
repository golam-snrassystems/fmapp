class UpdatePolicy {
  final bool forceUpdate;
  final String? patchNotes;

  UpdatePolicy({
    required this.forceUpdate,
    this.patchNotes,
  });

  factory UpdatePolicy.fromJson(Map<String, dynamic> json) {
    return UpdatePolicy(
      forceUpdate: json['force_update'] ?? false,
      patchNotes: json['patch_notes'],
    );
  }

  factory UpdatePolicy.defaults() {
    return UpdatePolicy(
      forceUpdate: false,
      patchNotes: null,
    );
  }
}
