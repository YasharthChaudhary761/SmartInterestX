import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import '../services/interest_service.dart';

class TransactionProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─────────────────────────────────────────
  // COMPUTED DASHBOARD TOTALS
  // These are calculated fresh every time _transactions changes
  // No extra Firestore queries needed
  // ─────────────────────────────────────────

  /// Total interest YOU have EARNED (on loans you gave out)
  double get totalInterestEarned {
    return _transactions
        .where((t) => t.type == TransactionType.given && !t.isSettled)
        .fold(0.0, (sum, t) {
      return sum +
          InterestService.calculateSimpleInterest(
            principal: t.amount,
            annualRate: t.interestRate,
            fromDate: t.startDate,
          );
    });
  }

  /// Total interest YOU OWE (on loans you took)
  double get totalInterestPaid {
    return _transactions
        .where((t) => t.type == TransactionType.taken && !t.isSettled)
        .fold(0.0, (sum, t) {
      return sum +
          InterestService.calculateSimpleInterest(
            principal: t.amount,
            annualRate: t.interestRate,
            fromDate: t.startDate,
          );
    });
  }

  /// Active transactions only (not settled)
  List<TransactionModel> get activeTransactions {
    return _transactions.where((t) => !t.isSettled).toList();
  }

  // ─────────────────────────────────────────
  // METHODS
  // ─────────────────────────────────────────

  /// Call this once when app starts — sets up real-time listener
  void listenToTransactions() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getActiveTransactions().listen(
      (transactionList) {
        _transactions = transactionList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Could not load transactions. Please try again.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Add a new loan — called from AddTransactionScreen
  Future<bool> addTransaction({
    required String contactId,
    required String contactName,
    required double amount,
    required TransactionType type,
    required double interestRate,
    required DateTime startDate,
  }) async {
    // Validation
    if (amount <= 0) {
      _errorMessage = 'Amount must be greater than zero.';
      notifyListeners();
      return false;
    }
    if (interestRate < 0 || interestRate > 100) {
      _errorMessage = 'Interest rate must be between 0 and 100.';
      notifyListeners();
      return false;
    }

    try {
      final newTransaction = TransactionModel(
        id: '',                        // Firestore auto-generates
        contactId: contactId,
        contactName: contactName,
        amount: amount,
        type: type,
        interestRate: interestRate,
        startDate: startDate,
        isSettled: false,
        createdAt: DateTime.now(),
      );
      await _firestoreService.addTransaction(newTransaction);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Settle a transaction — called from HomeScreen
  Future<void> settleTransaction(String transactionId) async {
    try {
      await _firestoreService.markAsSettled(transactionId);
      // No need to manually update _transactions —
      // the Firestore listener will fire automatically and refresh the list
    } catch (e) {
      _errorMessage = 'Could not settle transaction.';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}