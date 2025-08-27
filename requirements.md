🚀 Flutter Boilerplate – Features Document

This boilerplate provides a scalable and production-ready Flutter app foundation with Provider state management, Navigator 2.0 routing, Firebase integrations, and HTTP networking.

🔑 Core Features
1. State Management

Uses Provider for dependency injection and reactive UI updates

Centralized app providers for easy scalability

Example: AuthProvider for user authentication state

2. Navigation

Built with Navigator 2.0 (Router API)

Clean, declarative routing with RouterDelegate & RouteInformationParser

Supports dynamic navigation states (/, /login, /home)

Easy to expand for nested navigation and deep links

3. Theming

Light & dark themes with customizable color schemes

Centralized in AppTheme for consistency across the app

4. Networking

Configured with Flutter’s http package

ApiService ready for REST API calls

Error handling & response parsing setup

5. Firebase Authentication

Integrated with FirebaseAuth

Features:

Email/password sign-up & login

Auth state persistence (listens to changes in AuthProvider)

Logout support

6. Firestore Database

Integrated with Cloud Firestore

Service layer (FirestoreService) for CRUD operations

Example: store/retrieve user profiles & app data

7. Push Notifications

Configured with Firebase Cloud Messaging (FCM)

Notification handling in NotificationService

Supports:

Receiving background & foreground messages

Token management for user/device

8. Scalable Project Structure

Organized for clean architecture and maintainability:

lib/
 ├── main.dart
 ├── core/        # app setup (router, theme, providers)
 ├── services/    # API, Auth, Firestore, Notifications
 ├── models/      # Data models
 ├── providers/   # State management
 ├── views/       # Screens
 └── widgets/     # Reusable UI components

9. Ready-to-Use Screens

Splash Screen – initial app loading

Login Screen – Firebase authentication example

Home Screen – main app area after login

Profile Screen – placeholder for user data

10. Extensibility

Can be expanded with more Firebase services (Storage, Analytics, Remote Config)

Easy to add new providers, services, and views

Ready for modularization in larger apps

🖥️ Screens
1. Splash Screen

Initial loading screen

Checks Firebase auth state

Redirects to Login (if not logged in) or Election Category (if logged in)

2. Login Screen

Email/password login with FirebaseAuth

Includes a “Create Account” button → navigates to the Register Screen

“Forgot password” option (future extension)

Redirects to Election Category after successful login

3. Register/Sign Up Screen

Collects voter details:

Name

Phone Number

NIN (National Identification Number)

Email

Password

Registration flow:

User enters details & submits form

App creates FirebaseAuth email/password user

App triggers Firebase Phone Authentication → sends OTP to provided phone number

User enters OTP on OTP Verification Screen

If OTP is valid → save user details in Firestore under users collection:

{
  "uid": "firebase_uid",
  "name": "John Doe",
  "phone": "+2348012345678",
  "nin": "12345678901",
  "email": "john@example.com",
  "phoneVerified": true,
  "createdAt": "timestamp"
}


User is redirected to Election Category Screen

4. OTP Verification Screen

UI for entering the 6-digit OTP sent to the user’s phone

Uses FirebaseAuth verifyPhoneNumber() for SMS verification

On successful OTP verification:

Updates Firestore user document → phoneVerified = true

Navigates to Election Category Screen

5. Election Category Screen

Displays list of election categories (e.g., “Presidential”, “Senate”, “Local Gov.”)

Data fetched from Firestore (categories collection)

Clicking category → navigates to Candidate Selection

6. Candidate Selection Screen

Lists candidates for the chosen category

Displays candidate cards (candidate_card.dart)

User can select one candidate

State managed by VoteProvider

7. Selected Candidate Screen

Shows the candidate the user selected

Confirms vote submission

On confirm:

Saves vote in Firestore (votes collection)

Locks voting for that category (one vote per user)

Navigates to Result Screen

8. Result Screen

Displays real-time election results from Firestore

Shows total votes for each candidate (result_tile.dart)

Updates live as votes are cast (Firestore snapshot listener)

🔥 Firebase Usage in App

Authentication → Email/password login & OTP phone verification

Firestore → Stores:

Users (users collection with profile data + phone verification status)

Categories (categories)

Candidates (candidates)

Votes (votes)

Messaging → Push notifications for election announcements