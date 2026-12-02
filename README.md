# CraftyBay (Flutter)

Clean Architecture + Riverpod দিয়ে বানানো e-commerce app।
API: `https://ecom-rs8e.onrender.com/api` (Postman collection `simple-ecommerce`)।

## চালানোর নিয়ম

Flutter 3.24 বা নতুন লাগবে।

```bash
flutter create crafty_bay        # নতুন project (android/ios folder এর জন্য)
cd crafty_bay
# এই zip এর lib/, test/ আর pubspec.yaml দিয়ে project এর গুলো replace করুন
flutter pub get
flutter run
```

**Android release build এর জন্য** `android/app/src/main/AndroidManifest.xml` এ `<application>` এর আগে দিন:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

আর SSL payment page খুলতে `<manifest>` এর ভিতরে:

```xml
<queries>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
</queries>
```

> Render এর free server ঘুমিয়ে থাকে, তাই প্রথম request এ ৩০-৪০ সেকেন্ড লাগতে পারে।

## Folder structure

```
lib/
├── main.dart, app.dart
├── core/            ← সবার কাজে লাগে (কোনো layer এর উপর নির্ভর করে না)
│   ├── constants/   api_constants, app_colors
│   ├── di/          core_providers (Dio, token storage)
│   ├── network/     api_client, api_exception
│   ├── storage/     token_storage
│   ├── theme/       app_theme
│   └── utils/       json_utils, ui_utils, validators
├── domain/          ← শুধু Dart, Flutter/API কিছু চেনে না
│   ├── entities/    User, Product, CartItem ...
│   ├── repositories/ abstract class (interface)
│   └── usecases/    একটা কাজ = একটা class
├── data/            ← API এর সাথে কথা বলে
│   ├── models/      JSON -> Entity (fromJson)
│   ├── datasources/ আসল API call
│   └── repositories/ domain interface এর implementation
└── presentation/    ← UI + Riverpod
    ├── providers/   state (auth, cart, wishlist, product ...)
    ├── screens/     পূর্ণ পর্দা
    └── widgets/     ছোট ছোট reusable widget
```

নির্ভরতার দিক: `presentation → domain ← data`, আর `core` সবাই ব্যবহার করে।

## Data কীভাবে চলে (উদাহরণ: Cart)

`CartScreen` → `cartProvider` → `GetCartUseCase` → `CartRepository` (interface) → `CartRepositoryImpl` → `CartRemoteDataSource` → `ApiClient` → server

## Login কখন লাগে

Login ছাড়াই Home, Categories, product, search, review পড়া, Cart এ জিনিস রাখা সব করা যায়।
**Login লাগে শুধু:** Checkout, Wish List, Review লেখা/বদলানো, Profile।

- Guest এর Cart ফোনে জমে (`LocalCartDataSource`, SharedPreferences)।
- Checkout চাপলে login পর্দা আসে। Login শেষ হলে guest cart এর জিনিস নিজে থেকে server এর cart এ উঠে যায় (`CartNotifier`), তারপর Checkout খোলে।

## UI পর্দা ও API

| পর্দা | API |
|---|---|
| Splash | read-my-profile (token থাকলে) |
| Welcome Back (Email) | user-login |
| Complete Profile | user-signup |
| Enter OTP | verify-otp, resend-otp |
| Home | slide-list, category-list, product-list (tag: popular/special/new) |
| Categories / Electronics | category-list, product-list?category= |
| Product Details | read-product-by-id, read-brand, add-to-cart (guest হলে ফোনে), add-to-wishlist |
| Reviews / Create Review | review-list, create-review, update-review, delete-review |
| Cart | cart-item-list, update-cart-item, delete-cart-item |
| Checkout (বাড়তি) | create-order (cod / ssl) |
| Wish List | wishlist-item-list, delete-wishlist-item |
| Profile, My Orders (বাড়তি) | update-my-profile, order-list, read-order, cancel-order |
| **Admin Panel** (শুধু admin user) | brand-list, read-brand, create/update/delete-brand, category-list, read-category, create/update/delete-category, read-product-by-slug, create/update/delete-product, slide-list, create/delete-slide, order-list, update-order, delete-order, orders/transaction |

Admin Panel খোলে Profile এর "Admin Panel" বাটন থেকে, শুধু যে user এর `role` admin।

## জানা দরকার

- **Login flow:** API তে login এ password লাগে, তাই Email পর্দায় password ঘরও আছে। Design এর ক্রম (Email → OTP → Profile) এর বদলে হয়েছে Email → Complete Profile (signup) → OTP → Home, কারণ API তে signup আগে করতে হয়। OTP সবসময় `1234`।
- **Token** header এর নাম `token` (Authorization না)।
- **Home এর Popular / Special / New:** product এর `tags` এ `popular`, `special`, `new` থাকলে সেগুলো দেখায়। না থাকলে সব product দেখায়।
- **Search:** API তে search নেই, তাই product এনে নামে filter করা হয়।
- **JSON parsing:** Postman এ response এর নমুনা ছিল না, তাই parsing একটু নমনীয় করা আছে (`core/utils/json_utils.dart`)। কোনো field না দেখালে ঐ API এর আসল response দেখে `data/models/` এর `fromJson` ঠিক করুন।
- **Image এর সাথে পার্থক্য (API এর কারণে):** Email পর্দায় password ঘর ও "Create Account" আছে, কারণ API login এ password চায়। Create Review এ star নেই (image এর মতো)।
- **Review/Product list** server এ token চাইলে guest এর জন্য error আসতে পারে (Postman এ `token` header ছিল)।

## Test (শুধু unit আর widget)

```bash
flutter test                 # সব
flutter test test/unit       # শুধু unit
flutter test test/widget     # শুধু widget
```

- `test/helpers/` এ fake repository আর `TestEnv`; server লাগে না।
- `test/unit/` : JSON parsing, model, usecase, auth, cart, guest cart → server sync, admin body।
- `test/widget/` : সব পর্দা, guest/checkout login flow, admin panel।
