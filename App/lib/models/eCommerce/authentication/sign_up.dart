import 'dart:convert';

class SingUp {
  final String name;
  final String phone;
  final String? email; // Optional for passwordless
  final String firebaseIdToken; // Firebase ID token instead of password
  final String? country;
  final String phoneCode;
  
  SingUp({
    required this.name,
    required this.phone,
    this.email, // Optional
    required this.firebaseIdToken,
    this.country,
    required this.phoneCode,
  });

  SingUp copyWith({
    String? name,
    String? phone,
    String? email,
    String? firebaseIdToken,
    String? country,
    String? phoneCode,
  }) {
    return SingUp(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      firebaseIdToken: firebaseIdToken ?? this.firebaseIdToken,
      country: country ?? this.country,
      phoneCode: phoneCode ?? this.phoneCode,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'phone': phone,
      if (email != null && email!.isNotEmpty) 'email': email, // Only include if provided
      'firebase_id_token': firebaseIdToken,
      if (country != null) 'country': country,
      'phone_code': phoneCode,
    };
  }

  factory SingUp.fromMap(Map<String, dynamic> map) {
    return SingUp(
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      firebaseIdToken: map['firebase_id_token'] as String,
      country: map['country'] as String?,
      phoneCode: map['phone_code'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory SingUp.fromJson(String source) =>
      SingUp.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'SingUp(name: $name, phone: $phone, email: $email, country: $country, phoneCode: $phoneCode)';

  @override
  bool operator ==(covariant SingUp other) {
    if (identical(this, other)) return true;

    return other.name == name &&
        other.phone == phone &&
        other.firebaseIdToken == firebaseIdToken;
  }

  @override
  int get hashCode => name.hashCode ^ phone.hashCode ^ firebaseIdToken.hashCode;
}
