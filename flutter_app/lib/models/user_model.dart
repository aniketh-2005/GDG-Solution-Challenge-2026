class UserModel {
  final String uid;
  final String email;
  final String name;
  final String role;
  final double impactScore;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.impactScore = 0.0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    uid: json['uid'] ?? '',
    email: json['email'] ?? '',
    name: json['name'] ?? '',
    role: json['role'] ?? 'student',
    impactScore: (json['impact_score'] ?? 0).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'email': email,
    'name': name,
    'role': role,
    'impact_score': impactScore,
  };
}
