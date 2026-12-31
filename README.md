# EV Charging App

A cross-platform Flutter application for discovering EV charging stations, planning charging sessions, booking slots, and tracking rewards. The current project is a functional UI prototype with in-memory demo data and state.

## Features

- Splash, onboarding, login, guest access, and vehicle setup flows
- Interactive map-style home screen with quick filters and station search
- Charging station search and advanced filtering
- Station details, connector availability, tariff, amenities, and uptime information
- Walk-in charging flow for charging by amount, kWh, time, or battery state of charge
- Estimated cost and energy calculations
- Payment selection, live charging simulation, and completion receipt
- Charging slot booking and booking management
- Charging history with previous session receipts
- EV wallet and miles rewards
- Smart trip planning with route and charging-stop suggestions
- Voice assistant demo with language selection
- Profile and account options

## Screen Guide

| Screen | Function |
|---|---|
| Splash | Opens the app and shows the initial brand screen |
| Onboarding | Introduces station discovery, slot booking, and charging |
| Login | Accepts a phone number and supports sign-in or guest access |
| Vehicle Setup | Adds a two-wheel or four-wheel EV to the vehicle garage |
| Home / Map | Searches stations and displays available charging hubs |
| Station List | Lists charging stations and the active search/filter results |
| Station Filters | Filters stations by availability, current type, connector, power, tariff, amenities, rating, uptime, and operating hours |
| Station Details | Displays station information and opens walk-in or booking actions |
| Connector Selection | Selects an available DC or AC connector |
| Charging Mode | Configures charging by amount, kWh, duration, or target SOC |
| Charging Target | Shows target controls and the estimated session summary |
| Payment & Start | Selects a payment method and starts the charging session |
| Live Charging | Simulates a live charging session and allows it to be stopped |
| Charging Completed | Displays the receipt and completed-session information |
| Slot Booking | Selects a date, time, and connector for a reserved charging slot |
| My Bookings | Views upcoming, completed, and cancelled bookings |
| Charging History | Displays previous charging receipts |
| Miles & Rewards | Shows wallet and miles balances, redemption offers, and reward transactions |
| Trip Planner | Collects trip origin, destination, start SOC, and route preference |
| Trip Results | Shows the planned route and recommended charging stops |
| Voice Assistant | Provides a language-aware voice-assistant interaction demo |
| More | Displays profile options and account settings |

## App Structure

```text
lib/
|-- main.dart                  # App startup and route registration
|-- routes.dart                # Central route-name constants
|-- models/ev_models.dart      # Vehicles, stations, bookings, receipts, and filters
|-- state/app_state.dart       # In-memory app state and shared application actions
|-- theme/app_theme.dart       # Colors, spacing, radii, and text styles
|-- widgets/ev_components.dart # Reusable buttons, cards, headers, and navigation
|-- screens/                  # Application pages and feature flows
test/
|-- widget_test.dart           # Splash, charging, navigation, rewards, and booking tests
assets/images/                 # Application images
```

## Main State and Functions

Shared state is managed by `EvAppScope` and `EvAppState` with `ChangeNotifier`. Updates notify the screens that depend on the state.

Important function groups include:

- Authentication: `signIn`, `browseAsGuest`, and `updateUserName`
- Vehicle management: `addVehicle` and `selectVehicle`
- Station discovery: `setSearchQuery`, `applyFilters`, `selectStation`, and `toggleBookmark`
- Charging configuration: `setChargingMode`, `setTargetAmount`, `setTargetKwh`, `setTargetMinutes`, and `setTargetSoc`
- Charging completion: `completeChargingSession` and `openReceipt`
- Payments: `setPaymentMethod`
- Booking management: `addBooking` and `cancelBooking`
- Rewards: `redeemOffer`
- Trip planning: `updateTripPlan`

Demo session and booking data are held in memory. Restarting the app restores the initial sample state.

## Technologies

- Flutter
- Dart
- Material Design
- `ChangeNotifier` and `InheritedNotifier` for shared state
- Custom painters and widgets for the map, progress ring, and route preview

No third-party runtime packages are currently used in `pubspec.yaml` beyond Flutter and Cupertino icons.

## Supported Platforms

The project includes generated platform folders for:

- Android
- iOS
- Web
- Windows
- macOS
- Linux

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- A supported IDE such as Android Studio or VS Code
- Android, iOS, web, Windows, macOS, or Linux tooling for the selected target

Check your environment:

```bash
flutter doctor
```

### Install and Run

```bash
flutter pub get
flutter run
```

To run on a specific device:

```bash
flutter devices
flutter run -d <device-id>
```

## Testing

Run the widget test suite:

```bash
flutter test
```

The tests cover the onboarding and guest flow, station-to-receipt charging flow, bottom navigation, trip planning, voice assistant, rewards, and slot booking.

## Routes

The app uses named routes defined in `lib/routes.dart`.

```text
/                   Splash
/onboarding         Onboarding
/login              Login
/vehicle-setup      Vehicle setup
/home               Main map and navigation shell
/stations           Station list
/filters            Station filters
/station-details    Station details
/connector-selection
/charging-mode
/charging-target
/payment-start
/live-charging
/charging-completed
/slot-booking
/my-bookings
/charging-history
/miles-rewards
/trip-planner
/trip-results
/voice-assistant
/more
```

## Current Limitations

- Station locations and app data are demo/sample data
- Authentication does not connect to a backend
- Payments are simulated
- Charging progress is simulated in the app
- Slot availability is not synchronized with a real charging network
- Voice assistant responses are demo interactions
- Data does not persist after the app process restarts

## Backend Integration

The app can be extended by replacing `EvAppState` demo collections and actions with API calls or local persistence. Suggested integrations include Firebase or REST APIs for authentication, vehicle profiles, live station availability, reservations, payments, receipts, and rewards.
