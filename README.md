# Medicine Reminder

Daily medicine scheduler with local notifications, using Hive for storage and Provider for state management.

## Design
- Primary color: Teal
- Buttons/accents: Orange

## Features
- Add medicines with name, dose, and daily time
- Sorted home list (by time) with placeholder when empty
- Daily notification alarm at selected time (background friendly)
- Local persistence via Hive (no backend)

## Setup

```bash
flutter pub get
flutter run
```

On Android 13+, the app requests notification permission at startup.
On iOS, allow notifications when prompted.

## How to Use
- Tap + to add a medicine
- Fill in name, dose, and pick a time
- Save to schedule a daily reminder
- Delete an item to cancel its reminder

