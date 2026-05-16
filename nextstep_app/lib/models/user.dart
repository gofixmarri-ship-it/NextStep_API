class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.profileImage,
    this.isAdmin = false,
  });

  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? profileImage;
  final bool isAdmin;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: int.parse(json['id'].toString()),
      name: (json['name'] ?? '').toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      profileImage: json['profile_image']?.toString(),
      isAdmin: json['is_admin'].toString() == '1' || json['is_admin'] == true,
    );
  }
}
