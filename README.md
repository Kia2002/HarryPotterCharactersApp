# Harry Potter Characters App

An iOS application built with SwiftUI that displays detailed information about characters from the Harry Potter universe, powered by the public [HP API](https://hp-api.onrender.com/).

## Overview

Harry Potter Characters App provides a clean, native iOS experience for exploring the full cast of the Harry Potter series. The app follows the MVVM architectural pattern and leverages Swift's modern concurrency model to deliver responsive data fetching with proper loading, error, and empty state handling.

## Features

- Browse a complete list of Harry Potter characters with names and portrait images
- Pull-to-refresh for on-demand data updates
- Local search to filter characters by name in real time
- Detail screen with expanded character information
- Graceful loading, error, and empty state views
- Image placeholder fallback for missing or unavailable character portraits

## Tech Stack

| Category | Technology |
|---|---|
| Language | Swift |
| UI Framework | SwiftUI |
| Architecture | MVVM |
| Networking | URLSession with async/await |
| Minimum iOS Version | iOS 16+ |

## API

Character data is sourced from the public [HP API](https://hp-api.onrender.com/).

| Endpoint | Description |
|---|---|
| `GET /api/characters` | Returns the full list of Harry Potter characters |

> **Note:** The detail screen demonstrates individual character data display. The HP API does not provide a dedicated per-character endpoint, so character data is resolved from the full list response.

## Getting Started

### Prerequisites

- Xcode 14 or later
- macOS 12 (Monterey) or later
- iOS 16+ simulator or physical device

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/Kia2002/HarryPotterCharactersApp.git
   cd HarryPotterCharactersApp
   ```
2. Open the project in Xcode:
   ```bash
   open HarryPotterCharactersApp.xcodeproj
   ```
3. Select a target simulator or connected device.
4. Press **Run** (`⌘R`) to build and launch the app.

No external package dependencies are required.

## Project Structure

```
HarryPotterCharactersApp/
├── Models/          # Codable data models for character entities
├── ViewModels/      # MVVM view models handling data fetching and state
├── Views/           # SwiftUI views: character list, detail, and state screens
├── Networking/      # URLSession-based API client with async/await
└── Resources/       # Asset catalog and app configuration
```

## License

This project is intended for educational and portfolio purposes.
