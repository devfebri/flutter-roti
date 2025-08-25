class UserModel {
  final int? id;
  final String name;
  final String email;
  final String? username;
  final String? phone;
  final String? address;
  final String role;
  final int? kepalatokokiosId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    this.username,
    this.phone,
    this.address,
    required this.role,
    this.kepalatokokiosId,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      username: json['username']?.toString(),
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
      role: json['role']?.toString() ?? 'frontliner',
      kepalatokokiosId:
          json['kepalatokokios_id'] != null
              ? int.tryParse(json['kepalatokokios_id'].toString())
              : null,
      createdAt:
          json['created_at'] != null
              ? DateTime.tryParse(json['created_at'].toString())
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.tryParse(json['updated_at'].toString())
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'role': role,
    };

    if (id != null) data['id'] = id;
    if (username != null && username!.isNotEmpty) data['username'] = username;
    if (phone != null && phone!.isNotEmpty) data['phone'] = phone;
    if (address != null && address!.isNotEmpty) data['address'] = address;
    if (kepalatokokiosId != null) data['kepalatokokios_id'] = kepalatokokiosId;
    if (createdAt != null) data['created_at'] = createdAt!.toIso8601String();
    if (updatedAt != null) data['updated_at'] = updatedAt!.toIso8601String();

    return data;
  }

  Map<String, dynamic> toCreateJson({String? password}) {
    final Map<String, dynamic> data = toJson();
    if (password != null && password.isNotEmpty) {
      data['password'] = password;
      data['password_confirmation'] = password;
    }
    return data;
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? username,
    String? phone,
    String? address,
    String? role,
    int? kepalatokokiosId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role ?? this.role,
      kepalatokokiosId: kepalatokokiosId ?? this.kepalatokokiosId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get displayRole {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Admin';
      case 'pimpinan':
        return 'Pimpinan';
      case 'frontliner':
        return 'Frontliner';
      case 'kepalabakery':
        return 'Kepala Bakery';
      case 'kepalatokokios':
        return 'Kepala Toko Kios';
      default:
        return role.substring(0, 1).toUpperCase() + role.substring(1);
    }
  }

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return 'U';
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.username == username &&
        other.role == role;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        email.hashCode ^
        username.hashCode ^
        role.hashCode;
  }
}
