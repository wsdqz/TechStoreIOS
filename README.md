# Tech Store Admin (iOS)

Manager app of an electronics store. Flutter, Cubit (flutter_bloc), Cupertino widgets and native iOS Liquid Glass (`cupertino_native_better`, iOS 26+).
Orders and products are shared with the client app through Firebase Realtime Database (REST).

## Screenshots
| Login | Orders | Inventory | Edit |
|---|---|---|---|
| <img src="screenshots/login.png" width="200"> | <img src="screenshots/orders.png" width="200"> | <img src="screenshots/inventory.png" width="200"> | <img src="screenshots/form.png" width="200"> |

## Features
- PIN login, PIN stored in flutter_secure_storage (default `1234`)
- Orders dashboard with revenue, status switching and a badge for new orders
- Inventory with search (debounce), in-stock switch, pinned products
- Add and edit products (PUT)
- Global state with Cubit
- Loading, error with Retry, and success states
- Theme, order notes, pinned products and cache survive app restart
- Deep link `narxoz://store/product/<id>` (after login)
- Custom app icon and splash screen

## Structure
`lib/models`, `lib/providers` (cubits), `lib/services`, `lib/screens`, `lib/widgets`

## Run
```bash
flutter pub get
flutter run
```
