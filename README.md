# Task Management System

A comprehensive Task Management System built as a modern full-stack application. It features a robust Node.js REST API on the backend and a fully architected Flutter mobile application on the frontend.

## 🚀 Features

- **User Authentication**: Secure JWT-based Login and Registration. Short-lived Access Tokens and long-lived Refresh Tokens ensure a seamless and safe user experience.
- **Task Management CRUD**: Create, Read, Update, and Delete your personal tasks.
- **Advanced Listing**: Features server-side pagination, status filtering, and title-based searching capabilities.
- **Cross-Platform Mobile App**: Fully reactive Flutter UI utilizing Riverpod for scalable state management. Includes automatic token refreshing via Dio interceptors in the background without abruptly logging out users.

---

## 🛠️ Tech Stack

### Backend API (`/backend`)
*   **Engine**: Node.js & Express.js
*   **Language**: TypeScript
*   **Database**: SQLite (Perfect for getting started quickly without external DB containers!)
*   **ORM**: Prisma
*   **Security**: bcrypt, jsonwebtoken, helmet, cors

### Mobile App (`/mobile`)
*   **Framework**: Flutter
*   **State Management**: Riverpod (`flutter_riverpod`)
*   **Networking**: Dio (with dynamic token-refresh interceptors)
*   **Routing**: GoRouter
*   **Storage**: Flutter Secure Storage

---

## 💻 Getting Started

### 1. Backend Setup

Ensure you have [Node.js](https://nodejs.org/) installed on your machine.

```bash
# Navigate to the backend directory
cd backend

# Install dependencies
npm install

# Push the Prisma schema to the database (creates dev.db)
npx prisma db push

# Generate Prisma Client
npx prisma generate

# Start the development server (runs with hot-reloading)
npm run dev

# (Alternatively) To build and start production:
# npm run build && npm start
```

*The API will start running on `http://localhost:3000`.*

### 2. Mobile App Setup

Ensure you have the [Flutter SDK](https://flutter.dev/docs/get-started/install) installed and added to your system environment `PATH`. Because the codebase architecture has been scaffolded, you might need to generate the local native bindings first.

```bash
# Navigate to the mobile directory
cd mobile

# Install dependencies
flutter pub get

# (If your device / emulator requires the native platforms to be built, you can run:)
# flutter create .

# Run the Flutter App
flutter run
```

> **Note for Android Emulators**: The API Base URL in `lib/core/api_client.dart` is pre-configured to `http://10.0.2.2:3000` to correctly route localhost traffic from the Android emulator to your host machine's Node server.

---

## 📝 API Endpoints Summary

### Auth
*   `POST /auth/register`: Create a new user.
*   `POST /auth/login`: Authenticate and receive JWT tokens.
*   `POST /auth/refresh`: Supply a valid Refresh Token to get a new Access Token.
*   `POST /auth/logout`: Invalidate session on the client side.

### Tasks
*   `GET /tasks`: Fetch paginated tasks. Supports query parameters: `?page=1&limit=10&isCompleted=true&search=learn`.
*   `POST /tasks`: Create a new task.
*   `GET /tasks/:id`: Get a specific task by ID.
*   `PATCH /tasks/:id`: Update task title or description.
*   `PATCH /tasks/:id/toggle`: Toggle completion status instantaneously.
*   `DELETE /tasks/:id`: Delete a task.

---

### License
This project is open-source and available under the ISC License.
