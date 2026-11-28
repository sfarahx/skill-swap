# Skill Swap

A Flutter app for trading skills with no money involved. Each user lists the skills they offer and the skills they want, and the app shows people they can swap with.

## Features

- Sign up and log in with an account stored in a local SQLite database
- Browse people who match: they offer something you want, and you offer something they want
- Send a swap request by choosing one skill to learn and one to teach
- Accept or decline requests, with statuses Pending, Accepted and Declined
- Contact details are shown only after a swap is accepted
- Edit your profile and your offered and wanted skills
- Navigation with bottom tabs and a side drawer
- Responsive layout for phone and wide screens

## Tech

- Flutter
- SQLite through `sqflite` (and `sqflite_common_ffi_web` for Chrome)

## Run it

```
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome --web-port 8080
```

Use the same port every time, because the web database is stored per address. On an Android or iOS device or emulator, `flutter run` is enough.

## Demo accounts

All demo accounts use the password `123456`.

- sara@email.com (has a pending request from Alex)
- alex@example.com
- maya@example.com
- layla@example.com
- omar@example.com

## Project structure

- `lib/database_helper.dart`: tables, seed data and all queries
- `lib/models.dart`: `AppUser` and `Swap` classes
- `lib/*_screen.dart`: the screens
- `lib/widgets.dart`: reusable widgets