# FitX

Fully offline, deterministic fitness & hypertrophy tracker built with Flutter, Drift, Riverpod, and GoRouter.

## Architecture
- **Deterministic Calc Engine (`lib/domain/calc/`)**: Pure Dart formulas with zero ML or black-box weights (Mifflin-St Jeor / Katch-McArdle BMR, TDEE multipliers, US Navy & RFM body fat, Epley/Brzycki 1RM with +10% conservative deadlift adjustment, 10–20 sets/wk baseline scaled by experience & 5 body-type presets with a 22-set/wk hard cap, fat-mass lipolytic cap, diet breaks, natural gain rates, 12% M / 24% F recomp gate, progressive overload, active deload/overtraining rules, macro & 4-meal split nutrition with 0.5 g/kg fat floor, bonus-set credit, rolling 30-day consistency, and generalized weekly feedback loop).
- **Adaptive Scheduler (`lib/domain/calc/adaptive_scheduler.dart`)**: Rolling 7-day volume ledger anchored to user start date (no Monday calendar reset), carried-forward missed sets, per-muscle configurable recovery windows (default 48h), and behavioral skip alerts distinct from volume deficits.
- **Curated Exercise Library (`lib/data/seed/`)**: 240 manually curated exercises (20 per muscle group × 12 muscle groups) tagged for primary/secondary muscle credit and gym/home equipment context.
- **Local Persistence (`lib/data/db/app_database.dart`)**: Offline Drift SQLite schema (v3) + `FitxRepository`.
- **UI & Navigation (`lib/presentation/`, `lib/app/`)**: Dark Jet Black (`#0A0A0A`) theme with Red primary (`#B33030`) and Amber secondary/alerts (`#B8860B`), `go_router` 6-branch `StatefulShellRoute.indexedStack`, standard 6-tab [FitxBottomNavBar](lib/presentation/widgets/fitx_bottom_nav_bar.dart) default, and opt-in Nexus-style [RadialNavOverlay](lib/presentation/widgets/radial_bubble_nav.dart) long-press-and-drag gesture navigation.

## Setup & Verification (requires Flutter & Dart SDK)

```bash
# 1. Generate Android/iOS platform runners without overwriting lib/ or test/
flutter create . --project-name fitx --org com.fitx

# 2. Fetch packages
flutter pub get

# 3. Generate Drift code (lib/data/db/app_database.g.dart)
dart run build_runner build --delete-conflicting-outputs

# 4. Analyze and run calc-engine + catalog unit tests
dart analyze
flutter test
```
