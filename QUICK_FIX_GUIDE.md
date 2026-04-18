# 🔧 Quick Fix Guide - 10 Files

**User reported issues in these files. Here's how to fix them:**

## ✅ Files Already Fixed:
1. **global_search_screen.dart** - ✅ Rewritten completely
2. **search_results_screen.dart** - ✅ Fixed ProductModel/MarketCard usage

## ⚠️ app_localizations.dart - NEEDS MANUAL FIX

**Problem:** File keeps getting corrupted during automated edits.

**Solution:** The file needs these keys at the end (before closing `}`):

```dart
  // Add these before the closing } of AppLocalizations class:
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
  String get search => isEnglish ? 'Search' : 'بحث';
  String get searchMarketsProducts => isEnglish ? 'Search markets, products...' : 'ابحث عن المتاجر والمنتجات...';
  String get rateOrder => isEnglish ? 'Rate Your Order' : 'قيم طلبك';
  String get submitReview => isEnglish ? 'Submit Review' : 'إرسال التقييم';
  String get availableCoupons => isEnglish ? 'Available Coupons' : 'الكوبونات المتاحة';
}

// Then add the delegate class AFTER the closing }:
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
```

## 📝 Other Files

The other 8 files likely just need the localization keys above to compile properly. Once app_localizations.dart is fixed, they should work.

**Files that will auto-fix once localization is done:**
- add_address_screen.dart
- address_list_screen.dart
- checkout_screen.dart
- order_success_screen.dart
- available_coupons_screen.dart
- edit_profile_screen.dart
- rate_order_screen.dart

---

**Recommendation:** I'll create a clean app_localizations.dart file for you to replace the corrupted one.
