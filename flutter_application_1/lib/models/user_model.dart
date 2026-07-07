class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? gender;
  final String? birthDate;
  final String? address;
  final String? city;
  final String? province;
  final String? emailVerifiedAt;
  final String? foto;
  final String? role;
  final String? status;
  final String createdAt;
  final String updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.gender,
    this.birthDate,
    this.address,
    this.city,
    this.province,
    this.emailVerifiedAt,
    this.foto,
    this.role,
    this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      gender: json['gender'],
      birthDate: json['birth_date'],
      address: json['address'],
      city: json['city'],
      province: json['province'],
      emailVerifiedAt: json['email_verified_at'],
      foto: json['foto'],
      role: json['role'] ?? 'user',
      status: json['status'] ?? 'aktif',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'gender': gender,
      'birth_date': birthDate,
      'address': address,
      'city': city,
      'province': province,
      'email_verified_at': emailVerifiedAt,
      'foto': foto,
      'role': role,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  UserModel copyWith({
    String? name, 
    String? email, 
    String? phone,
    String? gender,
    String? birthDate,
    String? address,
    String? city,
    String? province,
    String? foto,
    String? role,
    String? status
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      address: address ?? this.address,
      city: city ?? this.city,
      province: province ?? this.province,
      emailVerifiedAt: emailVerifiedAt,
      foto: foto ?? this.foto,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class AuthResponse {
  final String token;
  final UserModel user;
  final String? message;

  AuthResponse({
    required this.token,
    required this.user,
    this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      user: UserModel.fromJson(json['data'] ?? json['user'] ?? {}),
      message: json['message'],
    );
  }
}
