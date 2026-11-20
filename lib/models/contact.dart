class Contact {
  const Contact({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    required this.phoneNumber,
    required this.email,
    required this.address,
  });

  final int? id;
  final String firstName;
  final String lastName;
  final String birthDate;
  final String phoneNumber;
  final String email;
  final String address;

  String get fullName => '$firstName $lastName';

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'birth_date': birthDate,
      'phone_number': phoneNumber,
      'email': email,
      'address': address,
    };
  }

  factory Contact.fromMap(Map<String, Object?> map) {
    return Contact(
      id: map['id'] as int,
      firstName: map['first_name'] as String,
      lastName: map['last_name'] as String,
      birthDate: map['birth_date'] as String,
      phoneNumber: map['phone_number'] as String,
      email: map['email'] as String,
      address: map['address'] as String,
    );
  }
}
