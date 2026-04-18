# 🧪 Ride Booking - Quick Test Guide

**Test these features to verify everything works!**

---

## 📋 Pre-Test Setup

### **1. Ensure Firebase is Running**
```bash
# Make sure your Firebase project is configured
# Check that Firestore rules are deployed
```

### **2. Create Test Data (Optional)**
You can create some test rides in Firestore to see the history screen populated.

---

## ✅ Test Scenarios

### **Test 1: Book a Ride** 🚗

1. **Open the app**
2. **On Home Screen:**
   - Find the blue "Book Your Ride" card
   - Tap on it

3. **On Book Ride Screen:**
   - Allow location permissions if prompted
   - Map should show your current location
   - Tap on the map to set a destination
   - Green marker = Pickup (your location)
   - Red marker = Destination (where you tapped)
   
4. **Verify:**
   - ✅ Route line appears between markers
   - ✅ Distance is calculated
   - ✅ Fare is displayed (10 SAR + 5 SAR/km)
   - ✅ "Book Ride" button is enabled

5. **Book the Ride:**
   - Tap "Book Ride" button
   - Should navigate to Ride Tracking Screen

---

### **Test 2: Track a Ride** 📍

1. **On Ride Tracking Screen:**
   - Map shows pickup and dropoff markers
   - Status indicator shows "Finding a driver..."
   - Pulsing animation on status card

2. **Verify UI Elements:**
   - ✅ Map displays correctly
   - ✅ Markers are visible
   - ✅ Status card at bottom
   - ✅ Ride details show:
     - Pickup address
     - Dropoff address
     - Distance
     - Estimated time
     - Fare

3. **Test Cancel:**
   - Tap "Cancel Ride" button
   - Confirmation dialog appears
   - Tap "Yes, Cancel"
   - Should return to previous screen
   - Success message appears

---

### **Test 3: Ride Completion Flow** ✨

**Note:** To test this, you'll need to manually update the ride status in Firestore:

1. **In Firestore Console:**
   - Go to `rides` collection
   - Find your ride document
   - Change `status` to `"completed"`
   - Add `completedAt` timestamp

2. **App Should:**
   - Automatically navigate to Completion Screen
   - Show success icon (green checkmark)
   - Display "Ride Completed!" message

3. **On Completion Screen:**
   - ✅ Fare breakdown shows:
     - Distance
     - Base fare (10 SAR)
     - Distance charge
     - Total fare
   - ✅ Payment method displayed
   - ✅ Star rating widget (tap to rate)
   - ✅ Review text field

4. **Test Rating:**
   - Tap on stars to rate (1-5)
   - Type a review (optional)
   - Tap "Complete & Pay"

5. **Verify Payment:**
   - If using wallet:
     - ✅ Balance is checked
     - ✅ Transaction is created
     - ✅ Balance is deducted
   - Success message appears
   - Returns to home screen

---

### **Test 4: View Ride History** 📜

1. **On Home Screen:**
   - Find the blue "Book Your Ride" card
   - Tap "View Ride History" at the bottom

2. **On Ride History Screen:**
   - ✅ Three tabs: All, Completed, Cancelled
   - ✅ Ride cards display:
     - Status chip (color-coded)
     - Date and time
     - Pickup address
     - Dropoff address
     - Distance
     - Fare

3. **Test Tabs:**
   - Tap "Completed" tab
   - Only completed rides show
   - Tap "Cancelled" tab
   - Only cancelled rides show
   - Tap "All" tab
   - All rides show

4. **Test Pull-to-Refresh:**
   - Pull down on the list
   - Loading indicator appears
   - List refreshes

5. **Test Empty State:**
   - If no rides in a tab
   - ✅ Taxi icon appears
   - ✅ "No rides found" message

---

### **Test 5: Ride Details** 📊

1. **From Ride History:**
   - Tap on any ride card

2. **On Ride Details Screen:**
   - ✅ Map shows route
   - ✅ Pickup marker (green)
   - ✅ Dropoff marker (red)
   - ✅ Status banner (color-coded)
   - ✅ Route section shows:
     - Pickup location
     - Dropoff location
   - ✅ Ride Information shows:
     - Distance
     - Estimated fare
     - Final fare
     - Payment method
     - Payment status

3. **Verify Timeline:**
   - ✅ Requested time
   - ✅ Accepted time (if applicable)
   - ✅ Started time (if applicable)
   - ✅ Completed time (if applicable)

4. **For Cancelled Rides:**
   - ✅ Cancellation reason displays

---

## 🐛 Common Issues & Solutions

### **Issue 1: Map Not Loading**
**Solution:**
- Check Google Maps API key in `AndroidManifest.xml` and `AppDelegate.swift`
- Ensure Maps SDK is enabled in Google Cloud Console
- Check internet connection

### **Issue 2: Location Permission Denied**
**Solution:**
- Go to device Settings
- Find your app
- Enable Location permissions
- Restart the app

### **Issue 3: "Insufficient Balance" Error**
**Solution:**
- Check wallet balance in Firestore
- Add test balance to wallet:
  ```
  wallets/{userId}
  {
    "balance": 100.0,
    "currency": "SAR"
  }
  ```

### **Issue 4: Ride Not Appearing in History**
**Solution:**
- Check that `customerId` in ride document matches current user ID
- Verify ride was created in Firestore
- Pull to refresh on history screen

### **Issue 5: Driver Info Not Showing**
**Solution:**
- Driver info only shows when `driverId` is assigned to ride
- For testing, manually add a driver document and assign to ride

---

## 📊 Test Data Examples

### **Create Test Wallet (Firestore)**
```
Collection: wallets
Document ID: {userId}
{
  "uid": "{userId}",
  "balance": 100.0,
  "currency": "SAR"
}
```

### **Create Test Ride (Firestore)**
```
Collection: rides
Document ID: auto-generated
{
  "rideId": "{auto-generated-id}",
  "customerId": "{your-user-id}",
  "status": "completed",
  "pickupLocation": {
    "_latitude": 24.7136,
    "_longitude": 46.6753
  },
  "dropoffLocation": {
    "_latitude": 24.7236,
    "_longitude": 46.6853
  },
  "pickupAddress": "King Fahd Road, Riyadh",
  "dropoffAddress": "Olaya Street, Riyadh",
  "distance": 5.2,
  "estimatedFare": 36.0,
  "finalFare": 36.0,
  "requestedAt": {timestamp},
  "completedAt": {timestamp},
  "paymentMethod": "wallet",
  "isPaid": true
}
```

---

## ✅ Test Checklist

### **Ride Booking:**
- [ ] Open book ride screen
- [ ] Map loads with current location
- [ ] Can tap to set destination
- [ ] Route displays
- [ ] Fare calculates correctly
- [ ] Can book ride
- [ ] Navigates to tracking

### **Ride Tracking:**
- [ ] Map displays
- [ ] Markers show correctly
- [ ] Status updates in real-time
- [ ] Can cancel ride
- [ ] Confirmation dialog works
- [ ] Auto-navigates to completion

### **Ride Completion:**
- [ ] Success screen displays
- [ ] Fare breakdown correct
- [ ] Can rate driver
- [ ] Can add review
- [ ] Payment processes
- [ ] Returns to home

### **Ride History:**
- [ ] History screen loads
- [ ] Tabs work correctly
- [ ] Ride cards display
- [ ] Pull-to-refresh works
- [ ] Empty states show
- [ ] Can tap for details

### **Ride Details:**
- [ ] Map displays
- [ ] All information shows
- [ ] Timeline is complete
- [ ] Status banner correct

---

## 🎯 Expected Results

After completing all tests:

✅ **Ride booking works end-to-end**  
✅ **Real-time tracking functions**  
✅ **Payment processing succeeds**  
✅ **History displays correctly**  
✅ **All UI elements render properly**  
✅ **Navigation flows smoothly**  
✅ **Error handling works**  

---

## 📝 Notes

- **Driver features** (accepting rides, updating location) require the Driver App
- For now, you can manually update ride status in Firestore to test different states
- Wallet balance must be sufficient for payment testing
- Location permissions must be granted

---

## 🚀 Ready to Test!

Follow the scenarios above and check off each item. If you encounter any issues, refer to the Common Issues section.

**Happy Testing!** 🎉
