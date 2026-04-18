import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String transactionId;
  final String type; // credit or debit
  final double amount;
  final String description;
  final String status; // pending, completed, failed
  final DateTime createdAt;

  TransactionModel({
    required this.transactionId,
    required this.type,
    required this.amount,
    required this.description,
    this.status = 'completed',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'transactionId': transactionId,
      'type': type,
      'amount': amount,
      'description': description,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      transactionId: map['transactionId'] ?? '',
      type: map['type'] ?? 'credit',
      amount: (map['amount'] ?? 0.0).toDouble(),
      description: map['description'] ?? '',
      status: map['status'] ?? 'completed',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  bool get isCredit => type == 'credit';

  bool get isDebit => type == 'debit';

  bool get isCompleted => status == 'completed';

  bool get isPending => status == 'pending';

  bool get isFailed => status == 'failed';
}

class WalletModel {
  final String uid; // User ID
  final double balance;
  final String currency;
  final List<TransactionModel> transactions;

  WalletModel({
    required this.uid,
    this.balance = 0.0,
    this.currency = 'USD',
    this.transactions = const [],
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'balance': balance,
      'currency': currency,
      // Transactions are stored in subcollection, not in main document
    };
  }

  // Create from Map
  factory WalletModel.fromMap(Map<String, dynamic> map,
      {List<TransactionModel>? transactions}) {
    return WalletModel(
      uid: map['uid'] ?? '',
      balance: (map['balance'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? 'USD',
      transactions: transactions ?? [],
    );
  }

  // Create from DocumentSnapshot
  factory WalletModel.fromSnapshot(DocumentSnapshot snapshot,
      {List<TransactionModel>? transactions}) {
    final data = snapshot.data() as Map<String, dynamic>;
    return WalletModel.fromMap(data, transactions: transactions);
  }

  // Copy with
  WalletModel copyWith({
    String? uid,
    double? balance,
    String? currency,
    List<TransactionModel>? transactions,
  }) {
    return WalletModel(
      uid: uid ?? this.uid,
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      transactions: transactions ?? this.transactions,
    );
  }

  // Add transaction
  WalletModel addTransaction(TransactionModel transaction) {
    final newTransactions = List<TransactionModel>.from(transactions)
      ..add(transaction);
    double newBalance = balance;

    if (transaction.isCompleted) {
      if (transaction.isCredit) {
        newBalance += transaction.amount;
      } else if (transaction.isDebit) {
        newBalance -= transaction.amount;
      }
    }

    return copyWith(
      balance: newBalance,
      transactions: newTransactions,
    );
  }

  // Check if user has sufficient balance
  bool hasSufficientBalance(double amount) {
    return balance >= amount;
  }
}
