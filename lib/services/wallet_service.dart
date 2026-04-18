import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wallet_model.dart';

class WalletService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get wallet by user ID
  Future<WalletModel?> getWallet(String userId) async {
    try {
      final doc = await _firestore.collection('wallets').doc(userId).get();
      if (doc.exists) {
        return WalletModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get wallet: $e');
    }
  }

  // Create wallet if not exists
  Future<void> createWallet(String userId) async {
    try {
      final doc = await _firestore.collection('wallets').doc(userId).get();
      if (!doc.exists) {
        final wallet = WalletModel(uid: userId);
        await _firestore.collection('wallets').doc(userId).set(wallet.toMap());
      }
    } catch (e) {
      throw Exception('Failed to create wallet: $e');
    }
  }

  // Get transactions stream
  Stream<List<TransactionModel>> getTransactionsStream(String userId) {
    return _firestore
        .collection('wallets')
        .doc(userId)
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Add transaction (Credit/Debit)
  Future<void> addTransaction(String userId, TransactionModel transaction) async {
    try {
      final walletRef = _firestore.collection('wallets').doc(userId);
      
      await _firestore.runTransaction((tx) async {
        final walletDoc = await tx.get(walletRef);
        
        if (!walletDoc.exists) {
          // Create wallet if not exists
          tx.set(walletRef, WalletModel(uid: userId).toMap());
        }

        // Add transaction to subcollection
        final transactionRef = walletRef.collection('transactions').doc(); // Auto ID
        // We use the auto-generated ID for the transaction document, 
        // but we might want to store the ID inside the document too.
        // The model has transactionId, let's use that if provided, or generate one.
        
        final transactionData = transaction.toMap();
        // Ensure ID matches if we want consistency, but for now let's assume the model has a valid ID or we generate one.
        // If transaction.transactionId is empty, we should probably generate one.
        
        tx.set(transactionRef, transactionData);

        // Update balance
        double currentBalance = walletDoc.exists 
            ? (walletDoc.data()?['balance'] ?? 0.0).toDouble() 
            : 0.0;
            
        double newBalance = currentBalance;
        if (transaction.isCompleted) {
          if (transaction.isCredit) {
            newBalance += transaction.amount;
          } else if (transaction.isDebit) {
            newBalance -= transaction.amount;
          }
        }

        tx.update(walletRef, {'balance': newBalance});
      });
    } catch (e) {
      throw Exception('Failed to add transaction: $e');
    }
  }
  
  // Get wallet stream
  Stream<WalletModel?> getWalletStream(String userId) {
    return _firestore.collection('wallets').doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return WalletModel.fromSnapshot(doc);
      }
      return null;
    });
  }
}
