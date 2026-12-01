# Stark Group Vehicle Management System (VMS) — Frontend

## Overview
A Flutter Web application for managing company vehicles, providing secure authentication and an interface for vehicle operations.

## Features
- User Authentication
- Vehicle Registration and Management
- View, Update, and Delete Vehicle Records
- Duplicate Vehicle Number Validation
- Backend REST API Integration
- Loading and Error Handling

## Technology Stack
- Flutter
- Dart
- REST API

## Backend Integration
The frontend communicates with a separate Java Spring Boot backend through REST APIs. Vehicle data is managed and stored in a MySQL database through the backend.

## Run Locally

**Prerequisites:** Flutter SDK (3.x), Dart SDK, and Google Chrome.

Clone the repository and run:

```bash
flutter pub get
flutter run -d chrome
```

By default, the application connects to `http://localhost:8080`.

To use a different backend:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://your-backend-url
```

## Live Application

**Website:** https://stark-vms-netlify-app.netlify.app

## Related Repository

**Backend:** https://github
