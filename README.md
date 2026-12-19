# 🏥 Medicare Plus — Medicine Reminder & Healthcare Application

A full-featured **Mobile Application Development (MAD) Semester Project** built using **Dart & Flutter** with a local **SQLite Database (`sqflite` & `sqflite_common_ffi`)**.

---

## 🌟 Project Overview

**Medicare Plus** is designed to solve a critical daily challenge: helping patients take their medicines strictly on time, track their health vitals, and book appointments with certified doctors from the comfort of their home. It also includes a specialized **Doctor Portal** where doctors can manage incoming appointments, approve or reject visits, and prescribe notes.

---

## 🚀 Key Features

### 1. 📱 Splash & Onboarding Screen
- Branded launch screen with smooth pulse animation (`ScaleTransition`, `FadeTransition`).
- Automatically routes to the Login screen with brand tagline.

### 2. 🔐 Dual-Role Authentication (Doctor & Patient)
- **Role Toggle**: Seamless toggle between Patient and Doctor interfaces.
- **SQLite User Storage**: Safe credential storage with email uniqueness validation.
- **One-Click Demo Login Buttons**: Pre-filled test buttons for quick examiner / presentation testing!

### 3. ⏰ Smart Medicine Reminder (Intake Tracker)
- **Full CRUD Support**: Add, view, edit, and delete medicine reminders.
- **Dosage & Type Badges**: Supports Tablet, Capsule, Syrup, Injection, and Drops.
- **Intake Routine**: Specify intake relative to food (Before Food, After Food, With Food, Empty Stomach, Before Sleep).
- **Time Picker & Date Range**: Pick exact scheduled dose times.
- **Daily Adherence Tracking**: Interactive progress bar displaying `%` of medicines taken today.
- **Filters & Search**: Filter by *All*, *Pending*, and *Taken* doses, plus instant search.

### 4. 👨‍⚕️ Doctor Appointment Booking (From Home)
- **Doctor Directory**: Browse doctors by specialization (Cardiologist, Neurologist, General Physician, Pediatrician, Orthopedic).
- **Ratings & Experience**: View doctor qualifications, hospital affiliation, and reviews.
- **Booking Flow**: Select date via `showDatePicker`, choose time slot chips, enter symptoms/concern.
- **Status Pipeline**: Appointments follow a real-world lifecycle:
  `Pending` ➔ `Approved` ➔ `Completed` (with doctor advice) or `Cancelled`.

### 5. 🩺 Doctor Portal / Dashboard
- Logged-in doctors can see their scheduled consultations.
- Quick statistics: Pending approvals, Approved visits, Completed count.
- Approve or Reject appointment requests.
- Mark appointments as completed and attach prescription / doctor advice notes.

### 6. ❤️ Health Vitals Tracker
- Log and monitor **Blood Pressure (mmHg)**, **Blood Sugar (mg/dL)**, **Heart Rate (bpm)**, and **Body Weight (kg)**.
- Status classification tags (*Normal*, *Warning*, *High*, *Low*).
- Persistent SQLite record keeping to share during medical consultations.

### 7. 🚨 24/7 SOS Emergency & First Aid Procedures
- Direct dialer simulation for emergency hotlines:
  - **Rescue 1122 (Ambulance)**
  - **Edhi Ambulance (115)**
  - **Police Helpline (15)**
  - **National Health Helpline (1166)**
- Step-by-step first aid instructions for Heart Attacks, Severe Bleeding, Burns, and Choking (Heimlich Maneuver).

---

## 🎨 Flutter Widgets Showcase (MAD Course Syllabus)

This project extensively showcases fundamental and advanced Flutter widgets:
- **Structural Widgets**: `Scaffold`, `AppBar`, `Drawer`, `UserAccountsDrawerHeader`, `BottomNavigationBar`, `SafeArea`.
- **Layout & Scrolling**: `CustomScrollView`, `SliverToBoxAdapter`, `SliverList`, `ListView.builder`, `GridView`, `Wrap`, `Column`, `Row`, `Stack`, `IndexedStack`.
- **Input & Form Handling**: `Form`, `GlobalKey<FormState>`, `TextFormField`, `DropdownButtonFormField`, `showDatePicker`, `showTimePicker`.
- **Selection & Interaction**: `ChoiceChip`, `Checkbox`, `PopupMenuButton`, `InkWell`, `GestureDetector`, `RefreshIndicator`.
- **Buttons**: `ElevatedButton`, `OutlinedButton`, `TextButton`, `IconButton`, `FloatingActionButton.extended`.
- **Feedback & Dialogs**: `AlertDialog`, `SnackBar`, `LinearProgressIndicator`, `CircularProgressIndicator`.
- **Animation & Theming**: `AnimationController`, `CurvedAnimation`, `ScaleTransition`, `FadeTransition`, `ThemeData (Material 3)`.

---

## 🗄️ SQLite Database Architecture

Database file: `medicare.db` managed via `DatabaseHelper` singleton:

| Table Name | Description | Key Fields |
| :--- | :--- | :--- |
| `users` | User credentials & roles | `id`, `name`, `email`, `password`, `role`, `specialization`, `hospital` |
| `medicines` | Reminders & schedules | `id`, `userId`, `name`, `dosage`, `type`, `time`, `mealRelation`, `isTaken` |
| `appointments` | Doctor appointments | `id`, `patientId`, `doctorId`, `date`, `time`, `problem`, `status`, `notes` |
| `vitals` | Health measurements | `id`, `userId`, `type`, `value`, `unit`, `status`, `recordedAt` |

---

## 🔑 Pre-Configured Demo Credentials

Use these credentials or click the **One-Click Demo Login** buttons on the login screen:

| Role | Email | Password | Details |
| :--- | :--- | :--- | :--- |
| **Patient** | `patient@medicare.com` | `123` | Ali Ahmed (Preloaded with reminders & vitals) |
| **Doctor** | `doctor@medicare.com` | `123` | Dr. Ayesha Malik (Cardiologist & General Physician) |

*You can also register brand new Patient or Doctor accounts anytime through the Register screen.*

---

## 💻 How to Run the Project

1. Open a terminal in the project directory:
   ```bash
   cd "C:\Users\Aneela Sarwar\.gemini\antigravity\scratch\med_reminder_app"
   ```

2. Fetch all dependencies:
   ```bash
   flutter pub get
   ```

3. Run on your preferred platform:
   - **On Android Emulator / Connected Phone:**
     ```bash
     flutter run
     ```
   - **On Windows Desktop (Native Fast Preview):**
     ```bash
     flutter run -d windows
     ```
   - **Run Automated Tests:**
     ```bash
     flutter test
     ```
