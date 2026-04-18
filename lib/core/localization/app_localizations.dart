import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
  _AppLocalizationsDelegate();

  // Get current language code
  String get languageCode => locale.languageCode;

  bool get isArabic => locale.languageCode == 'ar';

  bool get isEnglish => locale.languageCode == 'en';

  // ==================== App General ====================
  String get appName => isEnglish ? 'Deileife' : 'ديليف';

  String get appTagline =>
      isEnglish
          ? 'Your Delivery & Marketplace Partner'
          : 'شريكك في التوصيل والتسوق';

  // ==================== Bottom Navigation ====================
  String get home => isEnglish ? 'Home' : 'الرئيسية';

  String get orders => isEnglish ? 'Orders' : 'طلباتي';

  String get favorites => isEnglish ? 'Favorites' : 'المفضلة';

  String get profile => isEnglish ? 'Profile' : 'حسابي';

  // ==================== Home Screen ====================
  String get welcome => isEnglish ? 'Welcome' : 'مرحباً';

  String get searchHint =>
      isEnglish
          ? 'Search for stores, products, or destinations...'
          : 'ابحث عن متجر أو منتج أو وجهة...';

  String get categories => isEnglish ? 'Categories' : 'الفئات';

  String get allCategories => isEnglish ? 'All' : 'الكل';

  String get restaurants => isEnglish ? 'Restaurants' : 'مطاعم';

  String get homemadeFood => isEnglish ? 'Homemade Food' : 'أطعمة منزلية';

  String get cafes => isEnglish ? 'Cafes' : 'مقاهي';

  String get drinks => isEnglish ? 'Drinks' : 'مشروبات';

  String get desserts => isEnglish ? 'Desserts' : 'حلويات';

  String get groceries => isEnglish ? 'Groceries' : 'بقالة';

  String get household => isEnglish ? 'Household Items' : 'أدوات منزلية';

  String get other => isEnglish ? 'Other' : 'أخرى';

  String get requestRide => isEnglish ? 'Request Ride' : 'طلب توصيلة';

  String get specialOffers => isEnglish ? '🎁 Special Offers' : '🎁 عروض خاصة';

  String get discountUpTo => isEnglish ? 'Discount up to' : 'خصم يصل إلى';

  String get orderNow => isEnglish ? 'Order Now' : 'اطلب الآن';

  String get nearbyMarkets =>
      isEnglish ? '🏪 Nearby Markets' : '🏪 المتاجر القريبة';

  String get allMarkets => isEnglish ? '🏬 All Markets' : '🏬 جميع المتاجر';

  String get viewAll => isEnglish ? 'View All' : 'عرض الكل';

  String get loadingMarkets =>
      isEnglish ? 'Loading markets...' : 'جاري تحميل المتاجر...';

  String get noMarketsFound => isEnglish ? 'No markets found' : 'لا توجد متاجر';

  String get recentOrders => isEnglish ? '📦 Recent Orders' : '📦 طلباتك الأخيرة';

  String get noRecentOrders =>
      isEnglish ? 'No recent orders' : 'لا توجد طلبات سابقة';

  String get bookRide => isEnglish ? '🚗 Book Your Ride' : '🚗 احجز توصيلتك';

  String get rideDescription =>
      isEnglish
          ? 'Quick and safe rides to anywhere'
          : 'توصيل سريع وآمن إلى أي مكان';

  String get bookNow => isEnglish ? 'Book Now' : 'احجز الآن';

  String get recommendedForYou =>
      isEnglish ? '💡 Recommended For You' : '💡 مقترح لك';

  String get exploreNearby => isEnglish ? 'Explore Nearby' : 'اكتشف حولك';

  String get availableDrivers =>
      isEnglish ? 'Available Drivers' : 'سائقين متاحين';

  String get quickDelivery => isEnglish ? 'Quick Delivery' : 'توصيل سريع';

  String get safeSecure => isEnglish ? 'Safe & Secure' : 'آمن ومضمون';

  String get min => isEnglish ? 'min' : 'دقيقة';

  // ==================== Products ====================
  String get products => isEnglish ? 'Products' : 'المنتجات';

  String get todaysDeals => isEnglish ? '🔥 Today\'s Deals' : '🔥 عروض اليوم';

  String get bestSellers => isEnglish ? '⭐ Best Sellers' : '⭐ الأكثر مبيعاً';

  String get featuredProducts =>
      isEnglish ? '💎 Featured Products' : '💎 منتجات مميزة';

  String get newArrivals => isEnglish ? '🆕 New Arrivals' : '🆕 منتجات جديدة';

  String get off => isEnglish ? 'OFF' : 'خصم';

  String get sale => isEnglish ? 'Sale' : 'تخفيض';

  String get limitedOffer => isEnglish ? 'Limited Offer' : 'عرض محدود';

  String get endsIn => isEnglish ? 'Ends in' : 'ينتهي خلال';

  String get sold => isEnglish ? 'Sold' : 'مباع';

  String get inStock => isEnglish ? 'In Stock' : 'متوفر';

  String get outOfStock => isEnglish ? 'Out of Stock' : 'نفذت الكمية';

  String get addToCart => isEnglish ? 'Add to Cart' : 'أضف للسلة';

  String get buyNow => isEnglish ? 'Buy Now' : 'اشتري الآن';

  String get productDetails => isEnglish ? 'Product Details' : 'تفاصيل المنتج';

  String get description => isEnglish ? 'Description' : 'الوصف';

  String get reviews => isEnglish ? 'Reviews' : 'التقييمات';

  String get contactSeller => isEnglish ? 'Contact Seller' : 'تواصل مع البائع';

  String get viewAllProducts =>
      isEnglish ? 'View All Products' : 'عرض جميع المنتجات';

  String get noProductsFound =>
      isEnglish ? 'No products found' : 'لا توجد منتجات';

  String get loadingProducts =>
      isEnglish ? 'Loading products...' : 'جاري تحميل المنتجات...';

  // ==================== Market Details ====================
  String get rating => isEnglish ? 'Rating' : 'التقييم';

  String get distance => isEnglish ? 'Distance' : 'المسافة';

  String get deliveryAvailable =>
      isEnglish ? 'Delivery Available' : 'التوصيل متاح';

  String get open => isEnglish ? 'Open' : 'مفتوح';

  String get closed => isEnglish ? 'Closed' : 'مغلق';

  String get busy => isEnglish ? 'Busy' : 'مشغول';

  String get km => isEnglish ? 'km' : 'كم';

  String get meters => isEnglish ? 'm' : 'م';

  // ==================== Cart ====================
  String get cart => isEnglish ? 'Cart' : 'السلة';

  String get viewCart => isEnglish ? 'View Cart' : 'عرض السلة';

  String get checkout => isEnglish ? 'Checkout' : 'إتمام الطلب';

  String get emptyCart => isEnglish ? 'Your cart is empty' : 'سلتك فارغة';

  // ==================== Profile ====================
  String get myProfile => isEnglish ? 'My Profile' : 'الملف الشخصي';

  String get editProfile => isEnglish ? 'Edit Profile' : 'تعديل الملف الشخصي';

  String get settings => isEnglish ? 'Settings' : 'الإعدادات';

  String get language => isEnglish ? 'Language' : 'اللغة';

  String get changeLanguage => isEnglish ? 'Change Language' : 'تغيير اللغة';
  String get fullName => isEnglish ? 'Full Name' : 'الاسم الكامل';
  String get email => isEnglish ? 'Email' : 'البريد الإلكتروني';

  String get english => isEnglish ? 'English' : 'الإنجليزية';

  String get arabic => isEnglish ? 'Arabic' : 'العربية';

  String get logout => isEnglish ? 'Logout' : 'تسجيل الخروج';

  String get myAddresses => isEnglish ? 'My Addresses' : 'عناويني';

  String get myWallet => isEnglish ? 'My Wallet' : 'محفظتي';

  String get notifications => isEnglish ? 'Notifications' : 'الإشعارات';

  String get helpSupport => isEnglish ? 'Help & Support' : 'المساعدة والدعم';

  // ==================== Stats & Wallet ====================
  String get loyaltyPoints => isEnglish ? 'Loyalty Points' : 'نقاط الولاء';

  String get spent => isEnglish ? 'Spent' : 'المصروف';

  String get sar => isEnglish ? 'SAR' : 'ر.س';

  String get balance => isEnglish ? 'Balance' : 'الرصيد';
  String get currentBalance => isEnglish ? 'Current Balance' : 'الرصيد الحالي';
  String get topUp => isEnglish ? 'Top Up' : 'شحن الرصيد';
  String get withdraw => isEnglish ? 'Withdraw' : 'سحب الرصيد';
  String get recentTransactions => isEnglish ? 'Recent Transactions' : 'العمليات الأخيرة';
  String get noTransactions => isEnglish ? 'No transactions yet' : 'لا توجد عمليات بعد';

  // ==================== Common ====================
  String get save => isEnglish ? 'Save' : 'حفظ';

  String get cancel => isEnglish ? 'Cancel' : 'إلغاء';

  String get confirm => isEnglish ? 'Confirm' : 'تأكيد';

  String get delete => isEnglish ? 'Delete' : 'حذف';

  String get edit => isEnglish ? 'Edit' : 'تعديل';

  String get done => isEnglish ? 'Done' : 'تم';

  String get next => isEnglish ? 'Next' : 'التالي';

  String get back => isEnglish ? 'Back' : 'رجوع';

  String get yes => isEnglish ? 'Yes' : 'نعم';

  String get no => isEnglish ? 'No' : 'لا';

  String get ok => isEnglish ? 'OK' : 'حسناً';

  String get loading => isEnglish ? 'Loading...' : 'جاري التحميل...';

  String get error => isEnglish ? 'Error' : 'خطأ';

  String get success => isEnglish ? 'Success' : 'نجح';
  String get retry => isEnglish ? 'Retry' : 'إعادة المحاولة';

  String get comingSoon => isEnglish ? 'Coming Soon' : 'قريباً...';

  // ==================== Placeholder Screens ====================
  String get ordersScreen => isEnglish ? 'Orders Screen' : 'شاشة الطلبات';
  
  String get activeOrders => isEnglish ? 'Active' : 'نشطة';
  
  String get pastOrders => isEnglish ? 'History' : 'سابقة';

  String get favoritesScreen => isEnglish ? 'Favorites' : 'المفضلة';

  String get profileScreen => isEnglish ? 'Profile' : 'الملف الشخصي';

  String get cartScreen => isEnglish ? 'Shopping Cart' : 'سلة المشتريات';

  // ==================== Cart Actions ====================
  String get clearCart => isEnglish ? 'Clear Cart' : 'إفراغ السلة';
  String get clearCartConfirmation => isEnglish ? 'Are you sure you want to clear your cart?' : 'هل أنت متأكد من إفراغ السلة؟';
  String get clear => isEnglish ? 'Clear' : 'إفراغ';
  String get startShopping => isEnglish ? 'Start shopping to add items' : 'ابدأ التسوق لإضافة منتجات';
  String get subtotal => isEnglish ? 'Subtotal' : 'المجموع الفرعي';
  String get deliveryFee => isEnglish ? 'Delivery Fee' : 'رسوم التوصيل';
  String get total => isEnglish ? 'Total' : 'المجموع الكلي';
  String get startNewCart => isEnglish ? 'Start new cart?' : 'بدء سلة جديدة؟';
  String get clearAndAdd => isEnglish ? 'Clear & Add' : 'إفراغ وإضافة';
  String get addedToCart => isEnglish ? 'Added to cart' : 'تمت الإضافة للسلة';
  String get specialInstructions => isEnglish ? 'Special Instructions' : 'تعليمات خاصة';
  String get addNotes => isEnglish ? 'Add a note (e.g. no onions)' : 'أضف ملاحظة (مثلاً: بدون بصل)';

  // ==================== Market Details ====================
  String get marketNotFound => isEnglish ? 'Market not found' : 'المتجر غير موجود';
  String get menu => isEnglish ? 'Menu' : 'القائمة';
  String get info => isEnglish ? 'Info' : 'معلومات';
  String get deliveryTime => isEnglish ? 'Delivery Time' : 'وقت التوصيل';
  String get minOrder => isEnglish ? 'Min Order' : 'الحد الأدنى';
  String get noReviewsYet => isEnglish ? 'No reviews yet' : 'لا توجد تقييمات';
  String get about => isEnglish ? 'About' : 'عن المتجر';
  String get address => isEnglish ? 'Address' : 'العنوان';
  String get contact => isEnglish ? 'Contact' : 'تواصل';

  // ==================== Checkout & Address ====================
  String get selectAddress => isEnglish ? 'Select Address' : 'اختر عنوان';
  String get deliveryAddress => isEnglish ? 'Delivery Address' : 'عنوان التوصيل';
  String get change => isEnglish ? 'Change' : 'تغيير';
  String get paymentMethod => isEnglish ? 'Payment Method' : 'طريقة الدفع';
  String get cashOnDelivery => isEnglish ? 'Cash on Delivery' : 'الدفع عند الاستلام';
  String get orderSummary => isEnglish ? 'Order Summary' : 'ملخص الطلب';
  String get placeOrder => isEnglish ? 'Place Order' : 'إتمام الطلب';
  String get orderPlaced => isEnglish ? 'Order Placed Successfully!' : 'تم الطلب بنجاح!';
  String get orderPlacedMessage => isEnglish ? 'Your order has been placed and is being processed.' : 'تم استلام طلبك وجاري معالجته.';
  String get backToHome => isEnglish ? 'Back to Home' : 'العودة للرئيسية';
  String get noAddressesFound => isEnglish ? 'No addresses found' : 'لا توجد عناوين';
  String get addNewAddress => isEnglish ? 'Add New Address' : 'إضافة عنوان جديد';
  String get addressLabel => isEnglish ? 'Label (e.g. Home, Work)' : 'الاسم (مثلاً: المنزل، العمل)';
  String get fullAddress => isEnglish ? 'Full Address' : 'العنوان الكامل';
  String get building => isEnglish ? 'Building' : 'المبنى';
  String get floor => isEnglish ? 'Floor' : 'الطابق';
  String get apartment => isEnglish ? 'Apartment' : 'الشقة';
  String get phoneNumber => isEnglish ? 'Phone Number' : 'رقم الهاتف';
  String get deliveryInstructions => isEnglish ? 'Delivery Instructions' : 'تعليمات التوصيل';
  String get setAsDefault => isEnglish ? 'Set as default address' : 'تعيين كعنوان افتراضي';
  String get saveAddress => isEnglish ? 'Save Address' : 'حفظ العنوان';

  // ==================== Search ====================
  String get search => isEnglish ? 'Search' : 'بحث';
  String get searchMarketsProducts => isEnglish ? 'Search markets, products...' : 'ابحث عن المتاجر والمنتجات...';

  // ==================== Reviews ====================
  String get rateOrder => isEnglish ? 'Rate Your Order' : 'قيم طلبك';
  String get submitReview => isEnglish ? 'Submit Review' : 'إرسال التقييم';

  // ==================== Coupons ====================
  String get availableCoupons => isEnglish ? 'Available Coupons' : 'الكوبونات المتاحة';
  String get applyCoupon => isEnglish ? 'Apply Coupon' : 'تطبيق كوبون';
  String get enterCouponCode => isEnglish ? 'Enter coupon code' : 'أدخل رمز الكوبون';
  String get apply => isEnglish ? 'Apply' : 'تطبيق';
  String get viewAvailableCoupons => isEnglish ? 'View Available Coupons' : 'عرض الكوبونات المتاحة';
  String get saved => isEnglish ? 'Saved' : 'وفرت';
  String get remove => isEnglish ? 'Remove' : 'إزالة';
  String get discount => isEnglish ? 'Discount' : 'الخصم';


  // ==================== Order Management ====================
  String get myOrders => isEnglish ? 'My Orders' : 'طلباتي';
  String get all => isEnglish ? 'All' : 'الكل';
  String get active => isEnglish ? 'Active' : 'نشطة';
  String get delivered => isEnglish ? 'Delivered' : 'مكتملة';
  String get cancelled => isEnglish ? 'Cancelled' : 'ملغية';
  String get noActiveOrders => isEnglish ? 'No active orders' : 'لا توجد طلبات نشطة';
  String get noDeliveredOrders => isEnglish ? 'No delivered orders yet' : 'لا توجد طلبات مكتملة';
  String get noCancelledOrders => isEnglish ? 'No cancelled orders' : 'لا توجد طلبات ملغية';
  String get noOrders => isEnglish ? 'No orders yet' : 'لا توجد طلبات';
  String get startShoppingOrders => isEnglish ? 'Start shopping to see orders here' : 'ابدأ التسوق لرؤية الطلبات هنا';
  String get order => isEnglish ? 'Order' : 'طلب';
  String get item => isEnglish ? 'item' : 'منتج';
  String get items => isEnglish ? 'items' : 'منتجات';
  String get reorder => isEnglish ? 'Reorder' : 'إعادة الطلب';
  String get cancelOrder => isEnglish ? 'Cancel Order' : 'إلغاء الطلب';
  String get cancelOrderConfirmation => isEnglish ? 'Are you sure you want to cancel this order?' : 'هل أنت متأكد من إلغاء هذا الطلب؟';
  // yes and no already defined above
  String get orderDetails => isEnglish ? 'Order Details' : 'تفاصيل الطلب';
  String get orderProgress => isEnglish ? 'Order Progress' : 'حالة الطلب';
  String get orderPlacedStatus => isEnglish ? 'Order Placed' : 'تم الطلب';
  String get orderAccepted => isEnglish ? 'Accepted' : 'مقبول';
  String get preparing => isEnglish ? 'Preparing' : 'قيد التحضير';
  String get ready => isEnglish ? 'Ready' : 'جاهز';
  String get pickedUp => isEnglish ? 'Picked Up' : 'تم الاستلام';
  String get delivering => isEnglish ? 'Delivering' : 'قيد التوصيل';
  String get orderItems => isEnglish ? 'Order Items' : 'المنتجات';
  String get quantity => isEnglish ? 'Qty' : 'الكمية';
  // deliveryAddress, subtotal, deliveryFee, cashOnDelivery already defined above
  String get paymentSummary => isEnglish ? 'Payment Summary' : 'ملخص الدفع';
  String get card => isEnglish ? 'Card' : 'بطاقة';
  String get orderInformation => isEnglish ? 'Order Information' : 'معلومات الطلب';
  String get orderID => isEnglish ? 'Order ID' : 'رقم الطلب';
  String get orderDate => isEnglish ? 'Order Date' : 'تاريخ الطلب';
  String get acceptedAt => isEnglish ? 'Accepted At' : 'تاريخ القبول';
  String get deliveredAt => isEnglish ? 'Delivered At' : 'تاريخ التوصيل';

  // ==================== Notifications ====================
  // notifications already defined above
  String get markAllAsRead => isEnglish ? 'Mark all as read' : 'تعليم الكل كمقروء';
  String get deleteAll => isEnglish ? 'Delete All' : 'حذف الكل';
  String get rides => isEnglish ? 'Rides' : 'الرحلات';
  String get promotions => isEnglish ? 'Promotions' : 'العروض';
  String get noOrderNotifications => isEnglish ? 'No order notifications' : 'لا توجد إشعارات طلبات';
  String get noRideNotifications => isEnglish ? 'No ride notifications' : 'لا توجد إشعارات رحلات';
  String get noPromotions => isEnglish ? 'No promotions' : 'لا توجد عروض';
  String get noNotifications => isEnglish ? 'No notifications' : 'لا توجد إشعارات';
  String get deleteAllNotifications => isEnglish ? 'Delete All Notifications' : 'حذف كل الإشعارات';
  String get deleteAllNotificationsConfirmation => isEnglish ? 'Are you sure you want to delete all notifications?' : 'هل أنت متأكد من حذف كل الإشعارات؟';
  // delete already defined above
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
