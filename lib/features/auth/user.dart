import 'package:stucture/core/value_objects/email.dart';
import 'package:stucture/core/value_objects/phone_number.dart';

class User {
  final String id;
  final Email email;
  final PhoneNumber phone;

  const User({
    required this.id,
    required this.email,
    required this.phone,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    email: Email.parse(json['email'] as String),
    phone: PhoneNumber.parse(json['phone'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email.value,
    'phone': phone.value,
  };

  User copyWith({
    String? id,
    Email? email,
    PhoneNumber? phone,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is User &&
      other.id == id &&
      other.email == email &&
      other.phone == phone;

  @override
  int get hashCode => Object.hash(id, email, phone);

  @override
  String toString() => 'User(id: $id, email: $email, phone: $phone)';
}
