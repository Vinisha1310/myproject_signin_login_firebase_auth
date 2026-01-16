class PersonalData {
  final String id;
  final String username;
  final String phoneNumber;
  final String email;
  final String imageUrl;

  PersonalData({
    required this.id,
    required this.username,
    required this.phoneNumber,
    required this.email,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'phoneNumber': phoneNumber,
      'email': email,
      'imageUrl': imageUrl,
    };
  }

  factory PersonalData.fromMap(String id, Map<String, dynamic> map) {
    return PersonalData(
      id: id,
      username: map['username'],
      phoneNumber: map['phoneNumber'],
      email: map['email'],
      imageUrl: map['imageUrl'],
    );
  }
}