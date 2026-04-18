/// Firebase Firestore Collection Names and Field Names
class FirebaseConstants {
  FirebaseConstants._();

  // Collection Names
  static const String usersCollection = 'users';
  static const String driversCollection = 'drivers';
  static const String marketsCollection = 'markets';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String walletsCollection = 'wallets';
  static const String notificationsCollection = 'notifications';
  static const String transactionsCollection = 'transactions';

  // User Fields
  static const String uid = 'uid';
  static const String name = 'name';
  static const String email = 'email';
  static const String phone = 'phone';
  static const String role = 'role';
  static const String photoURL = 'photoURL';
  static const String createdAt = 'createdAt';
  static const String isActive = 'isActive';

  // User Roles
  static const String roleCustomer = 'customer';
  static const String roleDriver = 'driver';
  static const String roleMarket = 'market';

  // Driver Fields
  static const String userId = 'userId';
  static const String carModel = 'carModel';
  static const String carColor = 'carColor';
  static const String plateNumber = 'plateNumber';
  static const String licenseNumber = 'licenseNumber';
  static const String isVerified = 'isVerified';
  static const String isAvailable =
      'isAvailable'; // Used by both Driver and Product
  static const String rating = 'rating';
  static const String totalDeliveries = 'totalDeliveries';
  static const String currentLocation = 'currentLocation';

  // Market Fields
  static const String category = 'category';
  static const String description = 'description';
  static const String location = 'location';
  static const String address = 'address';
  static const String logoURL = 'logoURL';
  static const String coverURL = 'coverURL';
  static const String isOpen = 'isOpen';
  static const String openingHours = 'openingHours';

  // Market Categories
  static const String categoryRestaurant = 'restaurant';
  static const String categoryHomeCook = 'home_cook';
  static const String categoryStore = 'store';

  // Product Fields
  static const String productId = 'productId';
  static const String marketId = 'marketId';
  static const String price = 'price';
  static const String discount = 'discount';
  static const String finalPrice = 'finalPrice';
  static const String imageURL = 'imageURL';
  static const String stock = 'stock';

  // isAvailable already defined in Driver Fields (line 39) - shared field

  // Order Fields
  static const String orderId = 'orderId';
  static const String customerId = 'customerId';
  static const String driverId = 'driverId';
  static const String items = 'items';
  static const String subtotal = 'subtotal';
  static const String deliveryFee = 'deliveryFee';
  static const String total = 'total';
  static const String status = 'status';
  static const String pickupLocation = 'pickupLocation';
  static const String deliveryLocation = 'deliveryLocation';
  static const String pickupAddress = 'pickupAddress';
  static const String deliveryAddress = 'deliveryAddress';
  static const String customerNotes = 'customerNotes';
  static const String paymentMethod = 'paymentMethod';
  static const String paymentStatus = 'paymentStatus';
  static const String acceptedAt = 'acceptedAt';
  static const String deliveredAt = 'deliveredAt';

  // Order Status
  static const String statusPending = 'pending';
  static const String statusAccepted = 'accepted';
  static const String statusPreparing = 'preparing';
  static const String statusReady = 'ready';
  static const String statusPickedUp = 'picked_up';
  static const String statusDelivering = 'delivering';
  static const String statusDelivered = 'delivered';
  static const String statusCancelled = 'cancelled';

  // Payment Methods
  static const String paymentCash = 'cash';
  static const String paymentOnline = 'online';
  static const String paymentWallet = 'wallet';

  // Payment Status
  static const String paymentPending = 'pending';
  static const String paymentPaid = 'paid';
  static const String paymentRefunded = 'refunded';

  // Wallet Fields
  static const String balance = 'balance';
  static const String currency = 'currency';
  static const String transactions = 'transactions';

  // Transaction Fields
  static const String transactionId = 'transactionId';
  static const String type = 'type';
  static const String amount = 'amount';

  // Transaction Types
  static const String transactionCredit = 'credit';
  static const String transactionDebit = 'debit';

  // Notification Fields
  static const String notificationId = 'notificationId';
  static const String title = 'title';
  static const String body = 'body';
  static const String data = 'data';
  static const String isRead = 'isRead';
  static const String timestamp = 'timestamp';

  // Notification Types
  static const String notificationOrderUpdate = 'order_update';
  static const String notificationPromotion = 'promotion';
  static const String notificationGeneral = 'general';
}
