# 🔧 How to Deploy Firestore Rules

Since Firebase CLI is not initialized, deploy the rules manually:

## Option 1: Firebase Console (Recommended)

1. **Open Firebase Console**: https://console.firebase.google.com
2. **Select your project**
3. **Go to Firestore Database** (left sidebar)
4. **Click on "Rules" tab** (at the top)
5. **Copy the content from `firestore.rules` file**
6. **Paste it into the editor**
7. **Click "Publish"**

## Option 2: Copy-Paste Ready Rules

Copy this entire block and paste it in Firebase Console:

```
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {

    // USERS COLLECTION
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update, delete: if request.auth != null && request.auth.uid == userId;
      
      match /addresses/{addressId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /favorites/{favoriteId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }

    // RIDES COLLECTION (IMPORTANT - for ride booking)
    match /rides/{rideId} {
      allow read: if request.auth != null && 
        (resource.data.customerId == request.auth.uid || 
         resource.data.driverId == request.auth.uid);
      allow create: if request.auth != null && 
        request.resource.data.customerId == request.auth.uid;
      allow update: if request.auth != null;
    }

    match /ride_requests/{rideId} {
      allow read, write: if request.auth != null;
    }

    match /drivers/{driverId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null;
    }

    match /markets/{marketId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null;
    }

    match /products/{productId} {
      allow read: if true;
      allow create, update, delete: if request.auth != null;
    }

    match /orders/{orderId} {
      allow read, write: if request.auth != null;
    }

    match /wallets/{walletId} {
      allow read, write: if request.auth != null && request.auth.uid == walletId;
      
      match /transactions/{transactionId} {
        allow read, write: if request.auth != null && request.auth.uid == walletId;
      }
    }

    match /notifications/{notificationId} {
      allow read, write: if request.auth != null;
    }

    match /customers/{customerId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == customerId;
      allow update, delete: if request.auth != null && request.auth.uid == customerId;
    }

    match /carts/{cartId} {
      allow read, write: if request.auth != null;
    }

    match /addresses/{addressId} {
      allow read: if request.auth != null && resource.data.customerId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.customerId == request.auth.uid;
      allow update, delete: if request.auth != null && resource.data.customerId == request.auth.uid;
    }

    match /search_history/{historyId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }

    match /reviews/{reviewId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && resource.data.userId == request.auth.uid;
    }

    match /ratings/{ratingId} {
      allow read: if true;
      allow write: if request.auth != null;
    }

    match /coupons/{couponId} {
      allow read: if true;
      allow write: if request.auth != null;
    }

    match /coupon_usage/{usageId} {
      allow read: if request.auth != null && request.auth.uid == resource.data.customerId;
      allow create: if request.auth != null;
    }
  }
}
```

## After Publishing

1. **Wait 10-30 seconds** for rules to propagate
2. **Try booking a ride again** in the app
3. **It should work now!** ✅

## What Was Fixed

- ✅ Removed extra closing brace `}` that caused syntax error
- ✅ Added proper `rides` collection rules
- ✅ Fixed indentation and structure
- ✅ Added all missing collection rules

**The error you saw was because the `rides` collection didn't have proper permissions!**
