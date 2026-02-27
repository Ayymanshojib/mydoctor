# MyDoctor - Doctor Appointment Booking App

A Flutter application with a Firebase backend for a Doctor Appointment Booking System.

## Features
- **Authentication**: Sign up and log in via Firebase Email/Password Auth.
- **Booking Flow**: Users can book a doctor by specifying the doctor's name, picking a date and time, and proceeding with a demo 0-fee payment.
- **Real-time Status**: Users can view their appointments on their dashboard. The app listens to real-time changes using `StreamBuilder`.
- **Admin Dashboard**: Admin users can view all bookings across the platform. They can 'Confirm' or 'Reject' the bookings. The updates are pushed immediately to the users.

## How to Test
1. **Run the app**: Execute `flutter run` on your preferred device (e.g. Chrome, iOS, Android, macOS).
2. **Setup Admin**: Go to 'Sign Up', enter details, and toggle **Create Admin Account (Demo)** to ON.
3. **Setup User**: Either log out of the admin account or use a different device/incognito window to create a normal user account (Admin toggle OFF).
4. **Book Appointment**: Keep both accounts active if possible. As the user, click "Book Doctor", fill in details, and confirm the demo payment.
5. **Confirm Booking**: Switch to the admin dashboard. The new appointment will appear instantly. Click **Confirm**. The user's dashboard will instantly update from *Pending* (Orange) to *Confirmed* (Green).

## Technologies Used
- Flutter (Dart)
- Firebase Auth (Authentication)
- Cloud Firestore (Database)
- Firebase Core
