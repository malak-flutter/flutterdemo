class UserModel {
  final int id;
  final String name;
  final String email;
  final String city;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      city: json['address']['city'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'address': {'city': city},
  };
}