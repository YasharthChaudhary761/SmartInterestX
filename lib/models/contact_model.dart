import 'package:cloud_firestore/cloud_firestore.dart';

class ContactModel {
  final String id;
  final String name;
  final String mobile;
  final DateTime createdAt;

  ContactModel({
    required this.id,
    required this.name,
    required this.mobile,
    required this.createdAt,
  });

  // Firestore → Dart object
  factory ContactModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ContactModel(
      id: doc.id,
      name: data['name'] ?? '',
      mobile: data['mobile'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Dart object → Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mobile': mobile,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}