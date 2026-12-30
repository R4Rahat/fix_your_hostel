// client/lib/features/approvals/domain/pending_user.dart
class PendingUser {
  const PendingUser({
    required this.id,
    required this.name,
    required this.email,
    required this.rollNo,
    required this.hostelBlock,
    required this.roomNumber,
    required this.raw,
  });

  final String id;
  final String name;
  final String email;
  final String rollNo;
  final String hostelBlock;
  final String roomNumber;
  final Map<String, dynamic> raw; // for the existing card widget

  factory PendingUser.fromJson(Map<String, dynamic> json) => PendingUser(
    id: json['_id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    rollNo: json['rollNo']?.toString() ?? '',
    hostelBlock: json['hostelBlock']?.toString() ?? '',
    roomNumber: json['roomNumber']?.toString() ?? '',
    raw: json,
  );
}