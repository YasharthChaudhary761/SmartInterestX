import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';          // ← ADD THIS
import '../models/contact_model.dart';
import '../models/transaction_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;         // ← ADD THIS

  // ── CRITICAL CHANGE ──
  // Instead of flat collections, we now nest data under each user's UID:
  //
  //   users/{uid}/contacts/{contactId}
  //   users/{uid}/transactions/{transactionId}
  //
  // This means User A physically cannot access User B's documents,
  // even if they somehow call the method — Firestore Security Rules
  // enforce this at the server level too (see rules below).

  String get _uid => _auth.currentUser!.uid;  // shorthand used throughout

  CollectionReference get _contacts =>
      _db.collection('users').doc(_uid).collection('contacts');

  CollectionReference get _transactions =>
      _db.collection('users').doc(_uid).collection('transactions');

  // ─────────────────────────────────────────
  // CONTACTS — no logic change, just new path
  // ─────────────────────────────────────────

  Future<void> addContact(ContactModel contact) async {
    try {
      await _contacts.add(contact.toMap());
    } catch (e) {
      throw Exception('Failed to add contact: $e');
    }
  }

  Stream<List<ContactModel>> getContacts() {
    return _contacts
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ContactModel.fromFirestore(doc))
            .toList());
  }

  // ─────────────────────────────────────────
  // TRANSACTIONS — no logic change, just new path
  // ─────────────────────────────────────────

  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      await _transactions.add(transaction.toMap());
    } catch (e) {
      throw Exception('Failed to add transaction: $e');
    }
  }

  Stream<List<TransactionModel>> getActiveTransactions() {
    return _transactions
        .where('isSettled', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .toList());
  }

  Future<void> markAsSettled(String transactionId) async {
    try {
      await _transactions.doc(transactionId).update({'isSettled': true});
    } catch (e) {
      throw Exception('Failed to settle transaction: $e');
    }
  }
}