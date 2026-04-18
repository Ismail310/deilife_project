# 🚗 Feleife Driver App

Welcome to the Feleife Driver App! This application is designed for drivers to manage ride requests and delivery orders efficiently.

## 🌟 Key Features

### 1. Ride Management
- **Incoming Rides:** View real-time ride requests from customers.
- **Ride Acceptance:** Accept or reject rides with a single tap.
- **Active Ride Tracking:**
  - Navigate to pickup location.
  - Start the trip.
  - Track progress (simulated for now).
  - Complete the trip and collect fare.
- **Status Updates:** Real-time synchronization with the Customer App.

### 2. Delivery Order Management
- **Available Orders:** View a list of delivery orders from markets.
- **Order Acceptance:** Accept delivery tasks.
- **Delivery Flow:**
  - Pickup from market.
  - Deliver to customer.
  - Confirm delivery.

### 3. Notifications
- **Real-time Alerts:** Receive notifications for new rides, order updates, and promotions.
- **Management:** Mark notifications as read or delete them.

### 4. Driver Dashboard
- **Stats:** View daily earnings, number of rides, and rating.
- **Online/Offline Status:** Toggle availability.

## 📂 Project Structure

- **Screens:** `lib/screens/driver/`
  - `driver_home_screen.dart`: Main dashboard.
  - `incoming_rides_screen.dart`: List of new ride requests.
  - `driver_active_ride_screen.dart`: Active ride management.
  - `driver_active_trip_screen.dart`: Active delivery order management.
  - `driver_notifications_screen.dart`: Notifications list.
  - `driver_profile_screen.dart`: Driver profile and settings.
  - `driver_wallet_screen.dart`: Earnings and wallet.

- **Widgets:** `lib/screens/driver/widgets/`
  - `driver_ride_card.dart`: Card displaying ride details.
  - `driver_order_card.dart`: Card displaying order details.
  - `driver_stats_card.dart`: Dashboard statistics.

- **Services:** `lib/services/`
  - `driver_service.dart`: Handles Firestore interactions for rides and orders.
  - `notification_service.dart`: Handles notifications.

- **Models:** `lib/models/`
  - `ride_model.dart`: Data model for rides.
  - `order_model.dart`: Data model for orders.
  - `driver_model.dart`: Data model for driver profile.
  - `notification_model.dart`: Data model for notifications.

## 🚀 Getting Started

1. **Login:** Use your driver credentials to log in.
2. **Go Online:** Toggle the switch on the home screen to start receiving requests.
3. **Accept Requests:** Watch for incoming rides or check the "Available Orders" tab.

## 🧪 Testing

Refer to `DRIVER_APP_STEP2_COMPLETE.md` for detailed testing instructions.
