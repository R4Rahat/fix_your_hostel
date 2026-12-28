class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isApproved,
    this.rollNo,
    this.phone,
    this.hostelBlock,
    this.roomNumber,
  });

  final String id, name, email, role;
  final bool isApproved;
  final String? rollNo, phone, hostelBlock, roomNumber; // may be missing

  bool get isAdmin => role == 'admin';

  // server JSON -> User
  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        name: json['name'],
        email: json['email'],
        role: json['role'],
        isApproved: json['isApproved'] == true,
        rollNo: json['rollNo'],
        phone: json['phone'],
        hostelBlock: json['hostelBlock'],
        roomNumber: json['roomNumber'],
      );

  // User -> JSON, for saving on the phone
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'isApproved': isApproved,
        'rollNo': rollNo,
        'phone': phone,
        'hostelBlock': hostelBlock,
        'roomNumber': roomNumber,
      };
}