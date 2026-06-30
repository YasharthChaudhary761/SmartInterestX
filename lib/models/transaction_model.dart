import 'package:cloud_firestore/cloud_firestore.dart';

// Enum keeps "given"/"taken" type-safe throughout the app
enum TransactionType { given, taken }

class TransactionModel {
  final String id;
  final String contactId;
  final String contactName;   // cached so dashboard needs no extra query
  final double amount;
  final TransactionType type;
  final double interestRate;  // annual rate in %
  final DateTime startDate;
  final bool isSettled;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.amount,
    required this.type,
    required this.interestRate,
    required this.startDate,
    this.isSettled = false,
    required this.createdAt,
  });

  // Firestore → Dart object
  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TransactionModel(
      id: doc.id,
      contactId: data['contactId'] ?? '',
      contactName: data['contactName'] ?? '',
      amount: (data['amount'] as num).toDouble(),
      type: data['type'] == 'given'
          ? TransactionType.given
          : TransactionType.taken,
      interestRate: (data['interestRate'] as num).toDouble(),
      startDate: (data['startDate'] as Timestamp).toDate(),
      isSettled: data['isSettled'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Dart object → Firestore
  Map<String, dynamic> toMap() {
    return {
      'contactId': contactId,
      'contactName': contactName,
      'amount': amount,
      'type': type == TransactionType.given ? 'given' : 'taken',
      'interestRate': interestRate,
      'startDate': Timestamp.fromDate(startDate),
      'isSettled': isSettled,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}