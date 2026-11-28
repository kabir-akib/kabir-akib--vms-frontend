# Stark Group Vehicle Management System (VMS) — Frontend

## Project Overview
The Stark Group Vehicle Management System (VMS) is a Flutter Web application designed to manage company vehicles. It provides an interface for viewing, registering, updating, and deleting vehicle records.

## Features
- User Login and Authentication
- View Vehicle List
- Register New Vehicles
- Edit Vehicle Information
- Delete Vehicles
- Backend API Integration
- Loading and Error Handling
- Duplicate Vehicle Number Validation

## Technology Stack
- Flutter
- Dart
- REST API

## Backend Integration
The frontend communicates with a separate Java Spring Boot backend through REST APIs. Vehicle information is retrieved from and stored in a MySQL database through the backend.

## Run Locally

### Prerequisites
- Flutter SDK (3.x)
- Dart SDK
- Google Chrome

### Setup
1. Clone this repository.
2. Open the project folder in a terminal.
3. Install dependencies:

```bash
flutter pub get
```

4. Run the application (connects to `http://localhost:8080` by default):

```bash
flutter run -d chrome
```

To point at a different backend during local development:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://your-backend-host:port
```

## Deployment (Netlify)

### Environment Variables

| Variable | Description | Example |
|---|---|---|
| `API_BASE_URL` | Production backend base URL | `https://your-backend.onrender.com` |

Set `API_BASE_URL` as an **environment variable** in the Netlify UI (Site → Environment variables) before deploying.

### Netlify Configuration

The repository includes:
- **`netlify.toml`** — sets the build command to `bash ./netlify-build.sh` and the publish directory to `build/web`, plus a SPA redirect rule for Flutter Web routing.
- **`netlify-build.sh`** — downloads the Flutter SDK, runs `flutter pub get`, and builds with `--dart-define=API_BASE_URL=$API_BASE_URL`.

### Manual Netlify Deployment Steps

1. Push this repository to GitHub.
2. Log in to [Netlify](https://app.netlify.com) and click **Add new site → Import an existing project**.
3. Connect your GitHub account and select this repository.
4. Confirm the build settings (auto-detected from `netlify.toml`):
   - **Build command:** `bash ./netlify-build.sh`
   - **Publish directory:** `build/web`
5. Go to **Site → Environment variables** and add `API_BASE_URL` with your production backend URL.
6. Click **Deploy site**.

### Local Production Build

To build a release bundle locally (uses `http://localhost:8080` as the API URL):

```bash
flutter build web --release
```

To build with a specific production API URL:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://your-backend.onrender.com
```

The output is placed in `build/web/`.

## Project Structure
The project follows a feature-based Flutter structure, separating application configuration, models, services, routing, themes, and UI
## Related Repository

Backend: https://github.com/kabir-akib/vms-backend

---

Developed as part of the Stark Group Vehicle Management System project.
