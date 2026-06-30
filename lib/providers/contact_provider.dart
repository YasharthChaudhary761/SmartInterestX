import 'package:flutter/foundation.dart';
import '../models/contact_model.dart';
import '../services/firestore_service.dart';

class ContactProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // Private state — only this provider can modify these
  List<ContactModel> _contacts = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Public getters — screens read these, never write directly
  List<ContactModel> get contacts => _contacts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Call this once when the app starts (in main.dart)
  /// Sets up a real-time listener — list updates automatically
  void listenToContacts() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getContacts().listen(
      (contactList) {
        _contacts = contactList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners(); // tells all widgets listening to rebuild
      },
      onError: (error) {
        _errorMessage = 'Could not load contacts. Please try again.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Add a new contact — called from AddContactScreen
  Future<bool> addContact({
    required String name,
    required String mobile,
  }) async {
    // Basic validation before hitting Firestore
    if (name.trim().isEmpty || mobile.trim().isEmpty) {
      _errorMessage = 'Name and mobile number are required.';
      notifyListeners();
      return false;
    }

    if (mobile.trim().length != 10) {
      _errorMessage = 'Please enter a valid 10-digit mobile number.';
      notifyListeners();
      return false;
    }

    try {
      final newContact = ContactModel(
        id: '',                        // Firestore auto-generates this
        name: name.trim(),
        mobile: mobile.trim(),
        createdAt: DateTime.now(),
      );
      await _firestoreService.addContact(newContact);
      return true;                     // success — screen can navigate back
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear any error after it's been shown to the user
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}