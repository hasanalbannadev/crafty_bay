<div align="center">

# 🛍️ CraftyBay

### A Flutter e-commerce app built with Clean Architecture and Riverpod, powered by a live REST API

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State%20Management-Riverpod-00B8A9?style=for-the-badge)
![Dio](https://img.shields.io/badge/Networking-Dio-FF6F00?style=for-the-badge)
![Clean Architecture](https://img.shields.io/badge/Architecture-Clean-4CAF50?style=for-the-badge)

![Tests](https://img.shields.io/badge/tests-184%20passing-brightgreen?style=flat-square&logo=flutter&logoColor=white)
![Unit tests](https://img.shields.io/badge/unit%20tests-93-success?style=flat-square)
![Widget tests](https://img.shields.io/badge/widget%20tests-91-success?style=flat-square)
![Analyzer](https://img.shields.io/badge/flutter%20analyze-no%20issues-brightgreen?style=flat-square)
![Lints](https://img.shields.io/badge/lints-flutter__lints-blue?style=flat-square)
![Max file length](https://img.shields.io/badge/max%20file%20length-150%20lines-orange?style=flat-square)
![Material](https://img.shields.io/badge/UI-Material%203-757575?style=flat-square&logo=materialdesign&logoColor=white)
![REST API](https://img.shields.io/badge/API-REST%20%2B%20JSON-009688?style=flat-square)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Windows-lightgrey?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-yellow?style=flat-square)

</div>

---

## 📑 Table of contents

1. [About](#-about)
2. [Features](#-features)
3. [Screens](#-screens)
4. [Tech stack](#-tech-stack)
5. [Architecture](#-architecture)
6. [Sign in flow](#-sign-in-flow)
7. [API ↔ screen map](#-api--screen-map)
8. [Getting started](#-getting-started)
9. [Testing](#-testing)
10. [Design decisions](#-design-decisions)
11. [Known limitations](#-known-limitations)
12. [Roadmap](#-roadmap)
13. [Author](#-author)
14. [License](#-license)

## 📖 About

CraftyBay is a mobile shopping app. Everything on screen (slides, categories, brands, products, reviews, cart, wish list and orders) is loaded from the `simple-ecommerce` REST API:

```
https://ecom-rs8e.onrender.com/api
```

Guests can browse the shop and fill a cart without an account. Signing in is only asked for at **checkout**, and for the **wish list**, **reviews** and **profile**.

## ✨ Features

| | Feature | Details |
| --- | --- | --- |
| 🚀 | **Splash** | Logo splash, then straight to Home |
| 🏠 | **Home** | Slide banner, categories, Popular / Special / New sections, search box |
| 🗂️ | **Categories** | Category grid, product grid per category |
| 🔎 | **Search** | Search products by name |
| 📦 | **Product details** | Image slider, color and size pickers, quantity stepper, price, add to cart, wish list heart |
| ⭐ | **Reviews** | Review list, create a review, edit and delete your own review |
| 🛒 | **Cart** | Quantity buttons, delete, total price, Checkout. Works for guests too |
| ❤️ | **Wish List** | Add and remove from any product card |
| 🔐 | **Passwordless sign in** | Email → 4 box OTP with a 120 s timer and Resend Code → Complete Profile (new users) |
| 💾 | **Remembered session** | The token is stored on the device, so the user stays signed in after a restart |
| 🧾 | **Orders** | Cash on delivery checkout, My Orders list, order details, cancel pending orders |
| 👤 | **Profile** | View and update the profile, logout |
| 🧪 | **Tests** | 184 unit and widget tests, no network needed |

## 📱 Screens

Splash · Home · Categories · Electronics (product grid) · Product Details · Reviews · Create Review · Cart · Wish List · Welcome Back (email) · Enter OTP Code · Complete Profile · Profile · My Orders

> 📸 Add your screenshots here, for example `docs/screenshots/home.png`.

## 🧱 Tech stack

| Technology | Purpose |
| --- | --- |
| ![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) | UI toolkit |
| ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) | Language (records, pattern matching) |
| ![Riverpod](https://img.shields.io/badge/flutter__riverpod-2.x-00B8A9) | State management and dependency injection |
| ![Dio](https://img.shields.io/badge/dio-5.x-FF6F00) | HTTP client, adds the `token` header to every request |
| ![shared_preferences](https://img.shields.io/badge/shared__preferences-2.x-4285F4) | Token, guest cart and shipping address storage |
| ![cached_network_image](https://img.shields.io/badge/cached__network__image-3.x-34A853) | Cached images |
| ![flutter_test](https://img.shields.io/badge/flutter__test-unit%20%2B%20widget-success) | Unit and widget testing |
| ![flutter_lints](https://img.shields.io/badge/flutter__lints-4.x-blue) | Static analysis |

## 🏗️ Architecture

The project follows **Clean Architecture**. Dependencies only point inwards: `presentation → domain ← data`.

```text
lib/
├── main.dart, app.dart        # Entry point and root widget
├── core/                      # Shared code
│   ├── constants/             # API endpoints, colors
│   ├── di/                    # Core providers (SharedPreferences, storage)
│   ├── network/               # Dio client, ApiException
│   ├── storage/               # Token and address storage
│   ├── theme/                 # App theme
│   └── utils/                 # JSON helpers, validators, UI helpers
├── data/
│   ├── datasources/           # Remote (API) and local (guest cart) sources
│   ├── models/                # JSON → entity models (tolerant parsing)
│   └── repositories/          # Repository implementations
├── domain/
│   ├── entities/              # Plain Dart objects
│   ├── repositories/          # Abstract contracts
│   └── usecases/              # One class per action
└── presentation/
    ├── providers/             # Riverpod notifiers and providers
    ├── screens/               # One file per screen
    └── widgets/               # Small reusable widgets

test/
├── helpers/                   # Fake repositories, fixtures, pump helpers
├── unit/                      # Logic, models, notifiers, storage
└── widget/                    # Screens and shared widgets
```

Rules used in this code base:

- Every file is **150 lines or less**, so each file does one small job.
- All code comments and UI text are in English.
- Screens never call the API. They talk to providers, which call use cases, which call repositories.
- Tests use fake repositories, so they never touch the network.

## 🔑 Sign in flow

```text
Welcome Back (email)  ──Next──▶  Enter OTP Code  ──Next──▶  existing account  ──▶  signed in
                                        │
                                        └──────────────▶  new email  ──▶  Complete Profile  ──▶  signed in
```

1. The user enters an email on **Welcome Back** and taps **Next**.
2. On **Enter OTP Code** the user enters the 4 digit code. The API uses the static code `1234`. The screen shows *This code will expire in 120s* and a **Resend Code** button.
3. An existing account is signed in. A new email continues to **Complete Profile** (first name, last name, mobile, city, shipping address), which creates the account, verifies the OTP and signs in.
4. The token is stored with `shared_preferences` and restored on the next launch. A rejected token (401 / 403 / 404) signs the user out.
5. When a guest signs in, the guest cart is copied to the server cart.

## 🔌 API ↔ screen map

| Endpoint | Used by |
| --- | --- |
| `POST /auth/login`, `/auth/signup`, `/auth/verify-otp`, `/auth/resend-otp` | Email, OTP and Complete Profile screens |
| `GET /auth/profile`, `PATCH /auth/profile` | Session restore, Profile screen |
| `GET /slides` | Home banner |
| `GET /categories`, `GET /categories/:id` | Home, Categories |
| `GET /brands` | Product filters |
| `GET /products`, `GET /products/:id` | Home sections, category lists, search, product details |
| `GET/POST/PATCH/DELETE /reviews` | Reviews, Create Review |
| `GET/POST/PATCH/DELETE /cart` | Cart (signed in) |
| `GET/POST/DELETE /wishlist` | Wish List |
| `GET/POST /orders`, `PATCH /orders/:id` | Checkout, My Orders, cancel |

The admin endpoints of the Postman collection are implemented in the data layer (`AdminRepository`). The customer app has no admin screens.

## 🚀 Getting started

**Requirements:** Flutter 3.22 or newer (Dart 3.4 or newer).

```bash
# 1. Clone
git clone https://github.com/<your-username>/crafty_bay.git
cd crafty_bay

# 2. Generate the platform folders once (android, ios, web, windows)
flutter create . --project-name crafty_bay

# 3. Install packages
flutter pub get

# 4. Run
flutter run
```

> **Good to know**
> - The API runs on a free Render plan. After some inactivity the first request can take up to a minute while the server wakes up.
> - If an image does not load in Chrome, try an Android emulator, a phone or Windows desktop. Browsers apply CORS rules to images from other servers.
> - After `flutter create .`, delete the generated `test/widget_test.dart`. It refers to a `MyApp` class that this project does not have.

## 🧪 Testing

The project has **unit tests** and **widget tests** only. They run against fake repositories, so no network is needed.

```bash
flutter analyze                         # static analysis
flutter test                            # all 184 tests
flutter test test/unit                  # 93 unit tests
flutter test test/widget                # 91 widget tests
flutter test --coverage                 # writes coverage/lcov.info
flutter test --reporter expanded        # one line per test
```

| Folder | What it covers |
| --- | --- |
| `test/unit` | JSON and image helpers, models, validators, token and address storage, auth notifier (OTP flow), guest cart and its sync, cart and wish list notifiers, use cases, derived password |
| `test/widget` | Auth gate, Email, OTP, Complete Profile, Home, Main shell, Product card, Product details, Cart and checkout, guest checkout, Reviews, Create Review, Wish List, Profile, Orders, shared widgets |

## 🧠 Design decisions

- **Tolerant JSON parsing.** Helpers such as `unwrap`, `asList`, `asMap`, `findString` and `firstImage` accept the different shapes an API can return (wrapped in `data`, populated or plain ids, relative image paths).
- **Guest cart on the device.** A signed out user keeps a cart in `shared_preferences`. On sign in it is copied to the server and cleared.
- **One token header.** `ApiClient` adds the `token` header (the name used by the Postman collection) to every request.
- **Small files.** The 150 line limit forces small widgets and single purpose classes.

## ⚠️ Known limitations

- **Passwordless sign in is an adaptation.** The API requires a password, but the design has none. The app derives a password from the email (`lib/core/utils/passwordless.dart`). This keeps the flow working for this project but is **not real security**, and accounts created elsewhere with a different password cannot sign in here.
- **OTP is static.** The API accepts `1234`. The server does not check the OTP for accounts that are already verified.
- **Shipping address is stored locally.** The signup API has no address field, so the address is kept on the device. The postal code defaults to `1000`.
- **Cash on delivery only.** The API supports online payment, but the design has no payment screen.

## 🗺️ Roadmap

- [ ] Online payment (SSL) checkout
- [ ] Order tracking
- [ ] Localization
- [ ] Integration tests against a mock server

## 👤 Author

**Your Name**
GitHub: [@your-username](https://github.com/your-username) · LinkedIn: [your-profile](https://www.linkedin.com/in/your-profile)

## 📄 License

Released under the [MIT License](LICENSE).
