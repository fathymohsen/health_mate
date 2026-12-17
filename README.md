# Health Mate (رفيق الصحة)

Flutter application for managing daily medication schedules, tracking adherence and stock levels, logging blood pressure and blood sugar readings, and keeping doctor/emergency contacts accessible offline.

## Features

- **Daily Schedule**: View scheduled doses by day, mark doses as taken or skipped, and track daily adherence percentage.
- **Medications Management**: Add, edit, search, and filter medications with multiple daily times, meal timing, dose history, and automatic stock tracking with low-stock warnings.
- **Health Readings**: Log blood pressure and blood sugar readings with status indicators (Normal / High / Low), averages, and a recent trend chart.
- **Doctors & Emergency Contacts**: Save clinic details, upcoming appointments, and quick-copy emergency numbers.
- **Bilingual & Accessibility**: Instant Arabic (RTL) and English (LTR) switching plus a Large Text mode for elderly users.

## Tech Stack

- Flutter & Dart
- State Management: `flutter_bloc` (Cubit)
- Local Database: `sqflite` (SQLite)
- Preferences: `shared_preferences`
- Localization: `flutter_localizations` + `intl`

## Project Structure

```text
lib/
├── core/         # SQLite helper & Arabic/English strings
├── cubits/       # Medication, Readings, Doctors, and Settings cubits
├── models/       # Medication, DoseLog, HealthReading, Doctor
├── screens/      # Splash, Today, Medications, Readings, Doctors, Settings
├── widgets/      # Reusable dose cards, trend chart, empty state
├── app_theme.dart
└── main.dart
```

## Presentation

Full Arabic/English project presentation with screenshots of every screen:
- [Health_Mate_Presentation.pdf](docs/Health_Mate_Presentation.pdf)

## Run Locally

```bash
flutter pub get
flutter run
```
