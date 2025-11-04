# Transformation Buddy

A comprehensive Flutter mobile app for tracking body transformation through photos and data metrics.

## Features

### 📸 Body Transformation Photo Tracker
- Add unlimited body elements/parts to track (Front View, Side View, Arms, etc.)
- Camera with overlay of previous photo for perfect alignment
- Photo history for each element
- Generate GIF/video compilations of transformation progress
- View individual photos chronologically

### 📊 Data Record Tracker
- Create unlimited custom tracking parameters (Weight, Body Fat %, etc.)
- Add data entries with timestamps
- Flexible frequency tracking (Hour, Day, Week, Month)
- Interactive charts and graphs
- View trends and statistics

### 🎨 UI/UX
- Clean, minimalist, modern interface
- Material Design 3
- Dark mode support
- Responsive design
- Smooth animations

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Android Studio / Xcode
- Android device/emulator or iOS device/simulator

### Installation

1. Clone the repository
2. Install dependencies:
```bash
flutter pub get
```

3. Generate Hive adapters:
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

4. Run the app:
```bash
flutter run
```

## Architecture

The app follows Clean Architecture principles with:
- **Presentation Layer**: UI widgets and screens
- **Domain Layer**: Business logic and models
- **Data Layer**: Local storage and services

### State Management
- Riverpod for reactive state management

### Local Storage
- Hive for fast, efficient data persistence
- Separate boxes for photos and metrics

### Key Services
- CameraService: Photo capture with overlay
- ImageProcessingService: GIF/video generation
- StorageService: Data persistence

## Future Enhancements
- Google Drive backup integration
- Cloud synchronization
- Progress sharing
- Advanced analytics

## License
MIT License

