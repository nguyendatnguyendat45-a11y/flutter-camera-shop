// ======================================================================
// MODEL: User (dùng chung cho POST /auth/login và GET /auth/me)
// Token KHÔNG lưu trong User, token là việc của ApiService.
// ======================================================================
class User {
  final int id;
  final String username, firstName, lastName, email, image;

  User({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.image,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      image: json['image'],
    );
  }
}
