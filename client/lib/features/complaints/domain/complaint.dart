class Reporter {
  const Reporter({
    required this.id,
    this.name = 'Unknown',
    this.email = '',
    this.rollNo = '',
    this.hostelBlock = '',
    this.roomNumber = '',
    this.phone = '', // the server sends this only to the admin
  });

  final String id;
  final String name;
  final String email;
  final String rollNo;
  final String hostelBlock;
  final String roomNumber;
  final String phone;

  factory Reporter.fromJson(dynamic json) {
    // getIssues sends a full user object, other routes send only the id
    if (json is! Map<String, dynamic>) {
      return Reporter(id: json?.toString() ?? '');
    }
    return Reporter(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown',
      email: json['email']?.toString() ?? '',
      rollNo: json['rollNo']?.toString() ?? '',
      hostelBlock: json['hostelBlock']?.toString() ?? '',
      roomNumber: json['roomNumber']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }
}

class Complaint {
  const Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    required this.category,
    required this.images,
    required this.upvotes,
    required this.downvotes,
    required this.adminRemarks,
    required this.reporter,
    this.createdAt,
    this.raw = const{},
  });

  final String id;
  final String title;
  final String description;
  final String type; // public or private
  final String status; 
  final String category;
  final List<String> images;
  final List<String> upvotes; // ids of users who voted
  final List<String> downvotes;
  final String adminRemarks;
  final Reporter reporter;
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  bool get isPrivate => type == 'private';

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      type: json['type']?.toString() ?? 'public',
      status: json['status']?.toString() ?? 'pending',
      category: json['category']?.toString() ?? 'other',
      images: List<String>.from(json['images'] ?? []),
      upvotes: List<String>.from(json['upvotes'] ?? []),
      downvotes: List<String>.from(json['downvotes'] ?? []),
      adminRemarks: json['adminRemarks']?.toString() ?? '',
      reporter: Reporter.fromJson(json['createdBy']),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      raw:json,
    );
  }
}