# MediBook – Doctor Appointment & Healthcare Management App

Cross-platform Flutter front end for **MediBook**, built from the high-fidelity Figma prototype created in Assessment 3 (ICT725 User Experience and Mobile Application Development – Assessment 4).

- Figma prototype: https://www.figma.com/proto/Ysj7ZmcHGM2mzQMm79TVOr/MediBook---Doctor-Appointment-App?page-id=0:1&node-id=1-3715&p=f&viewport=734,432,0.16&t=RVpkSDQBfQ2EArd-1&scaling=scale-down&content-scaling=responsive
- Android build: [`release/MediBook.apk`](release/MediBook.apk)

## Implemented features
| # | Feature | Screens |
|---|---------|---------|
| 1 | Onboarding & authentication | Splash, 3 onboarding pages, Sign up, Login, Forgot password (with validation) |
| 2 | Doctor discovery | Home (live/popular/featured doctors, categories), Find Doctors (live search), Doctor Details, My Doctors (favourites) |
| 3 | Appointment booking & payment | Appointment form, Calendar + time + reminder, Select Time (date tabs, slots, next availability), Payment Method (UPI / Card / Insurance), Booking Confirmation |
| 4 | Appointment management | My Appointments (search, filters, Upcoming/Completed/Cancelled), Reschedule, Cancel, View details, Book again |
| 5 | Video consultation | Live call screen, timer, mute/camera/end call, live comments |
| 6 | Medical records | Empty state, Add Records (images, record for, type, date), records list |
| 7 | Profile, Settings & Menu | Animated side menu, Profile edit, Settings, Privacy & Policy, Log-out confirmation |

## Project structure
```
lib/
  main.dart            App entry
  theme.dart           Colours / typography (Rubik) from the Figma design
  data.dart            Models + AppState (ChangeNotifier)
  widgets/common.dart  Reusable UI components
  screens/             auth, home (shell + menu), doctors, booking, appointments, video, records, profile
test/                  Widget tests for the end-to-end booking flows
shots_test/ + shots/   Screenshot generator and generated screenshots
```

## Run
```bash
flutter pub get
flutter test
flutter run            # or: flutter build apk --release
```
Requires Flutter 3.24+ (Dart 3.5). No API keys or backend needed.
