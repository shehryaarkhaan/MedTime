/// The person using the app. Every field may be empty until they fill it in.
class UserProfile {
  const UserProfile({this.name = '', this.email = '', this.phone = ''});

  final String name;
  final String email;
  final String phone;

  Map<String, Object?> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
      };

  factory UserProfile.fromJson(Map<String, Object?> json) => UserProfile(
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
      );
}

/// Form rules. Each returns an error message, or null when the value is fine.
class ProfileValidators {
  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your full name';
    if (v.length < 2) return 'Name must be at least 2 characters';
    if (v.length > 50) return 'Name must be 50 characters or less';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email address';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
      return 'Enter a valid email, like name@example.com';
    }
    return null;
  }

  /// Optional: empty is fine.
  static String? phone(String? value) {
    final v = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (v.isEmpty) return null;
    if (!RegExp(r'^\+?\d{7,15}$').hasMatch(v)) {
      return 'Enter 7 to 15 digits, for example 0300 1234567';
    }
    return null;
  }
}