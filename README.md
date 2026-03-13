# Eco Equity

Eco Equity is a Flutter investment dashboard that helps users track both portfolio performance and the environmental impact of the companies they invest in.

## Features

- Add stocks manually or by search
- View live stock pricing data
- Track ESG score, sustainability rating, and CO2 impact per stock
- See a portfolio-level green score
- Review a responsive dashboard with per-stock breakdowns
- Includes custom app icon, responsive layouts, and scroll-based UI animations

## Tech Stack

- Flutter
- Dart
- Provider for state management
- Dio for API calls
- Clean architecture-inspired feature structure
- Shared Preferences for local persistence

## Project Structure

- `lib/core`: app-wide config, theming, error handling, and utilities
- `lib/features/portfolio/data`: models, data sources, and repository implementation
- `lib/features/portfolio/domain`: entities and use cases
- `lib/features/portfolio/presentation`: providers, pages, and widgets

## Getting Started

1. Install Flutter 3.35+ and a working Android Studio / Xcode setup.
2. From the project root, run:

```bash
flutter pub get
flutter run
```

## Optional Sustainability API Configuration

The app can run with market data and local/demo sustainability handling by default. To connect a sustainability API, pass these values at runtime:

```bash
flutter run \
  --dart-define=STOCK_API_BASE_URL=https://query1.finance.yahoo.com \
  --dart-define=SUSTAINABILITY_API_BASE_URL=YOUR_BASE_URL \
  --dart-define=SUSTAINABILITY_API_KEY=YOUR_API_KEY \
  --dart-define=SUSTAINABILITY_API_PATH=/api/v1/companies/{symbol}
```

## Repository Setup

If you are pushing this project to GitHub for the first time:

```bash
git init
git add .
git commit -m "first commit"
git branch -M main
git remote add origin https://github.com/Paul91810/Eco-Equity.git
git push -u origin main
```

If the remote already exists, skip the `git remote add origin ...` step.
