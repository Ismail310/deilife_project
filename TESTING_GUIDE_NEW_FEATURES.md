# 🧪 Complete Testing Guide - New Features

**App Status:** ✅ Running  
**Features to Test:** Search System, Reviews & Ratings, Coupons

---

## 📋 Pre-Testing Setup

### Required Test Data in Firestore:

1. **Markets Collection** - Need at least 2-3 markets with:
   - `name`, `category`, `logoURL`, `uid`
   
2. **Products Collection** - Need at least 3-5 products with:
   - `name`, `category`, `images` (array), `price`, `finalPrice`, `marketId`

3. **Coupons Collection** - Create test coupons:
   ```json
   {
     "code": "SAVE20",
     "discountType": "percentage",
     "discountValue": 20,
     "isActive": true,
     "validFrom": <current_date>,
     "validUntil": <future_date>,
     "usageLimit": 100,
     "usedCount": 0,
     "minOrderAmount": 50,
     "applicableMarkets": []
   }
   ```

---

## 🔍 PHASE 1: Search System Testing

### Test 1.1: Global Search Access
**Steps:**
1. Open the app
2. On the home screen, locate the search bar at the top
3. **Tap on the search bar**
4. ✅ **Expected:** Navigate to Global Search Screen with:
   - White search input field
   - "Search markets, products..." placeholder
   - Empty state showing search icon and "Start searching..." message

### Test 1.2: Search History
**Steps:**
1. In Global Search Screen, type "pizza" and press Enter/Search
2. Go back to home, tap search bar again
3. ✅ **Expected:** See "Recent Searches" section with "pizza" listed
4. **Tap on "pizza"** in history
5. ✅ **Expected:** Navigate to search results for "pizza"

### Test 1.3: Search Suggestions
**Steps:**
1. In Global Search Screen, start typing "bur..."
2. ✅ **Expected:** See suggestions dropdown appear (if you have products/markets with "bur" in name)
3. **Tap on a suggestion**
4. ✅ **Expected:** Navigate to search results for that term

### Test 1.4: Search Results - All Tab
**Steps:**
1. Search for a term that matches both markets and products (e.g., "food")
2. ✅ **Expected:** See search results screen with:
   - Query in app bar title
   - Result count (e.g., "5 results")
   - Three tabs: "All", "Markets", "Products"
   - Markets section with market cards
   - Products section with product cards

### Test 1.5: Search Results - Markets Tab
**Steps:**
1. From search results, **tap "Markets" tab**
2. ✅ **Expected:** See only market results
3. **Tap on a market card**
4. ✅ **Expected:** Navigate to Market Details Screen

### Test 1.6: Search Results - Products Tab
**Steps:**
1. From search results, **tap "Products" tab**
2. ✅ **Expected:** See only product results with:
   - Product image
   - Product name
   - Category
   - Price
3. **Tap on a product card**
4. ✅ **Expected:** Navigate to Product Details Screen

### Test 1.7: Search Filters
**Steps:**
1. On search results screen, **tap filter icon** (top right)
2. ✅ **Expected:** See filter bottom sheet with:
   - Sort options (Relevance, Price, Rating)
   - Category filters
   - Price range
3. Select filters and tap "Apply"
4. ✅ **Expected:** Results update based on filters
5. ✅ **Expected:** Filter icon shows indicator dot

### Test 1.8: Clear Search History
**Steps:**
1. Go to Global Search Screen
2. **Tap "Clear All"** button in Recent Searches
3. ✅ **Expected:** All search history removed
4. ✅ **Expected:** See "Start searching..." empty state

### Test 1.9: In-Market Search
**Steps:**
1. Navigate to any Market Details Screen
2. **Tap the search icon** in the app bar
3. ✅ **Expected:** See search dialog for that specific market
4. Type product name and search
5. ✅ **Expected:** See only products from that market

---

## ⭐ PHASE 2: Reviews & Ratings Testing

### Test 2.1: View Market Reviews
**Steps:**
1. Navigate to any Market Details Screen
2. **Tap "Reviews" tab**
3. ✅ **Expected:** See:
   - Rating summary (average rating, star distribution)
   - List of review cards (if reviews exist)
   - OR "No reviews yet" message

### Test 2.2: Rating Summary
**Steps:**
1. On Reviews tab with existing reviews
2. ✅ **Expected:** See rating summary showing:
   - Average rating (e.g., 4.5 ⭐)
   - Total number of ratings
   - Bar chart showing 5-star to 1-star distribution

### Test 2.3: View All Reviews
**Steps:**
1. On Reviews tab, **tap "View All Reviews"** button
2. ✅ **Expected:** Navigate to All Reviews Screen showing:
   - Market/product name in app bar
   - Rating summary at top
   - Full list of reviews

### Test 2.4: Sort Reviews
**Steps:**
1. On All Reviews Screen, **tap sort dropdown** (top right)
2. ✅ **Expected:** See sort options:
   - Most Recent
   - Most Helpful
   - Highest Rating
   - Lowest Rating
3. Select "Most Helpful"
4. ✅ **Expected:** Reviews reorder by helpful count

### Test 2.5: Filter Reviews by Rating
**Steps:**
1. On All Reviews Screen, **tap filter icon**
2. Select "4 stars & up"
3. ✅ **Expected:** See only reviews with 4+ stars

### Test 2.6: Rate an Order (After Delivery)
**Steps:**
1. Go to Orders screen
2. Find a **completed/delivered order**
3. **Tap "Rate Order"** button
4. ✅ **Expected:** Navigate to Rate Order Screen showing:
   - Order details
   - Star rating selector (1-5 stars)
   - Comment text field
   - "Submit Review" button

### Test 2.7: Submit Review
**Steps:**
1. On Rate Order Screen:
   - **Tap stars** to select rating (e.g., 4 stars)
   - **Type comment** (e.g., "Great food, fast delivery!")
   - **Tap "Submit Review"**
2. ✅ **Expected:** 
   - Success message shown
   - Navigate back to orders
   - Review saved to Firestore

### Test 2.8: Mark Review as Helpful
**Steps:**
1. On a review card, **tap "Helpful" button**
2. ✅ **Expected:** 
   - Helpful count increases by 1
   - Button changes state (highlighted)

### Test 2.9: Review Card Display
**Steps:**
1. View any review card
2. ✅ **Expected:** See:
   - Reviewer name
   - Star rating
   - Time ago (e.g., "2 days ago")
   - Review comment
   - "Verified Purchase" badge (if applicable)
   - Helpful count and button

---

## 🎟️ PHASE 3: Coupons System Testing

### Test 3.1: Browse Available Coupons
**Steps:**
1. From home or profile screen, navigate to coupons
   - **(Manual navigation required - add menu item or button)**
   - OR directly open: `AvailableCouponsScreen()`
2. ✅ **Expected:** See Available Coupons Screen with:
   - "Available Coupons" title
   - List of coupon cards

### Test 3.2: Coupon Card Display
**Steps:**
1. View a coupon card
2. ✅ **Expected:** See:
   - Discount badge (e.g., "20% OFF")
   - Coupon code (e.g., "SAVE20")
   - Validity dates
   - Minimum order amount
   - Maximum discount (if applicable)
   - "Copy" button

### Test 3.3: Copy Coupon Code
**Steps:**
1. **Tap "Copy" button** on a coupon card
2. ✅ **Expected:** 
   - "Copied!" message appears
   - Code copied to clipboard
3. **Paste** in any text field to verify
4. ✅ **Expected:** Coupon code appears

### Test 3.4: Filter Coupons by Market
**Steps:**
1. On Available Coupons Screen with `marketId` parameter
2. ✅ **Expected:** See only coupons applicable to that market

### Test 3.5: View Coupon Details
**Steps:**
1. View each coupon card
2. ✅ **Expected:** See different coupon types:
   - Percentage discounts (e.g., "20% OFF")
   - Fixed amount discounts (e.g., "$10 OFF")
   - Different validity periods
   - Different minimum order amounts

---

## 🛒 BONUS: Coupon Application (If Integrated)

### Test 3.6: Apply Coupon at Checkout
**Steps:**
1. Add items to cart
2. Go to Checkout Screen
3. **Find coupon input field** (if integrated)
4. **Type coupon code** (e.g., "SAVE20")
5. **Tap "Apply"**
6. ✅ **Expected:**
   - Discount calculated and shown
   - Total price reduced
   - Coupon details displayed

### Test 3.7: Invalid Coupon
**Steps:**
1. At checkout, enter invalid code (e.g., "INVALID123")
2. **Tap "Apply"**
3. ✅ **Expected:** Error message: "Invalid coupon code"

### Test 3.8: Expired Coupon
**Steps:**
1. Create expired coupon in Firestore
2. Try to apply it
3. ✅ **Expected:** Error message: "Coupon has expired"

### Test 3.9: Minimum Order Not Met
**Steps:**
1. Add items totaling less than coupon minimum (e.g., $30 when min is $50)
2. Try to apply coupon
3. ✅ **Expected:** Error message: "Minimum order amount not met"

---

## 📊 Testing Checklist Summary

### Phase 1: Search System
- [ ] Global search access
- [ ] Search history saves and displays
- [ ] Search suggestions work
- [ ] All tab shows both markets and products
- [ ] Markets tab filters correctly
- [ ] Products tab filters correctly
- [ ] Search filters apply correctly
- [ ] Clear history works
- [ ] In-market search works

### Phase 2: Reviews & Ratings
- [ ] Reviews tab displays on market details
- [ ] Rating summary calculates correctly
- [ ] View all reviews navigation works
- [ ] Sort reviews works
- [ ] Filter reviews by rating works
- [ ] Rate order screen displays
- [ ] Submit review saves to Firestore
- [ ] Mark as helpful increments count
- [ ] Review cards display all info

### Phase 3: Coupons
- [ ] Available coupons screen displays
- [ ] Coupon cards show all details
- [ ] Copy coupon code works
- [ ] Filter by market works
- [ ] Different coupon types display
- [ ] Apply coupon validates correctly (if integrated)
- [ ] Invalid coupon shows error (if integrated)
- [ ] Expired coupon shows error (if integrated)
- [ ] Minimum order validation works (if integrated)

---

## 🐛 Common Issues to Watch For

### Search Issues:
- Empty results when data exists → Check Firestore indexes
- Search not saving history → Check user authentication
- Filters not applying → Check filter logic in SearchService

### Review Issues:
- Reviews not showing → Check Firestore rules for `/reviews` collection
- Can't submit review → Check authentication and Firestore write permissions
- Rating not updating → Check aggregation logic in ReviewService

### Coupon Issues:
- Coupons not displaying → Check Firestore `/coupons` collection
- Copy not working → Check clipboard permissions
- Validation failing → Check coupon dates and conditions in Firestore

---

## 📝 Notes

1. **Test with real Firebase data** - Make sure you have actual data in Firestore
2. **Test as authenticated user** - Most features require login
3. **Check Firestore Console** - Verify data is being saved correctly
4. **Test edge cases** - Empty states, no internet, etc.
5. **Test on real device** - Some features may behave differently than emulator

---

**Happy Testing!** 🎉

If you find any issues, check:
1. Firestore data exists
2. Firestore rules allow read/write
3. User is authenticated
4. Internet connection is active
