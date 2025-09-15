class User {
  final String id;
  final String username;
  final String name;
  final String email;
  final String token;

  User({
    required this.id,
    required this.username,
    required this.name,
    required this.email,
    required this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      username: json['username'] ?? '',
      name: "${json['firstName'] ?? ''} ${json['lastName'] ?? ''}",
      email: json['email'] ?? '',
      token: json['token'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "username": username,
      "name": name,
      "email": email,
      "token": token,
    };
  }
}
