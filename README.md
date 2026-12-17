# CampusOS — Smart Campus Companion

A cross-platform Flutter mobile application that unifies all campus services for students, administration, and staff at COMSATS University Islamabad, Sahiwal Campus.

##  Features

- **Smart Transport** — 19+ bus routes, driver info, QR entry/exit, live bus tracking
- **Smart Library** — Book search, real-time availability, borrow/return tracking
- **CUI AI Assistant** — Rule-based chatbot (English + Roman Urdu)
- **Issue Reporting** — Submit issues with photos, 4-step tracking, admin portal
- **Class Timetable** — Section-wise personalized schedule
- **GPA Calculator** — Official COMSATS 4.0 scale, Semester + CGPA history
- **Real-Time Notifications** — Firestore + FCM push alerts, unread badge
- **Explore Campus** — Block directory (A/B/C/D/W) and 12 Labs info
- **Student Profile** — Firebase-authenticated profile management

##  Tech Stack

| Category | Technology |
|---|---|
| Frontend | Flutter (Dart) |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore (NoSQL) |
| Push Notifications | Firebase Cloud Messaging (FCM) |
| Local Storage | SharedPreferences |
| QR Feature | qr_flutter + mobile_scanner |
| UI Style | Glassmorphism (BackdropFilter + Blur) |
| Architecture | Clean Architecture (UI / Logic / Data) |

##  Architecture

3-Tier Clean Architecture:
- **Presentation Layer (UI)** — Screens, Widgets
- **Business Logic Layer** — Services (Auth, Notification, Issue, Library, GPA)
- **Data Layer** — Firestore, Firebase Auth, SharedPreferences, Local Assets

##  Team Members

- Safeha Fatima — FA24-BCS-213
- Javeria Arshad — FA24-BCS-209
- Iman Zahid — FA24-BCS-231

##  Supervisor

Mr. Ali Sher Kashif Joya

## 🏛️ University

COMSATS University Islamabad, Sahiwal Campus
