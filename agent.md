# Splitwise Flutter Application - Agent Guide & Architecture

## Project Overview
A complete, bug-free, cross-platform expense sharing and debt settlement application built with Flutter, inspired by Splitwise and modernized with a sleek, intuitive fintech design (Cash App / Revolut aesthetic). 

It eliminates confusing financial jargon like "owe" and "owed", replacing them with plain human terms (**"You Get"** and **"You Pay"**), features visual flow indicators (`Avatar A ── $X ──▶ Avatar B`), includes an email login and onboarding flow with 1-tap demo access, and provides offline persistence with realistic sample data.

## Architecture
- **Language & Framework**: Dart 3.14 / Flutter 3.50
- **Design System**: Modern Fintech Design (Soft 20px squircle corners, Emerald `#10B981` & Coral `#F43F5E` accents, clean cards, pastel badges)
- **State Management**: `ChangeNotifier` + `Provider` (Clean separation of concerns, highly testable)
- **Storage**: JSON Local File & `SharedPreferences` Persistence
- **Domain Algorithms**:
  - `DebtSimplifier`: Greedy Min-Cash-Flow algorithm reducing $O(N^2)$ pairwise debts down to at most $N-1$ optimal transactions with zero math required by users.
  - `SplitCalculator`: Handles Equal splits (with 0-cent-loss remainder distribution), Exact custom amounts, Percentage splits (100% sum verification), and Share-based ratios.

## Directory Structure
```
faltter/
├── lib/
│   ├── main.dart                          # App Entrypoint, Modern Theme, Auth Router
│   ├── models/
│   │   ├── member.dart                    # Member / User model with JSON serialization
│   │   ├── group.dart                     # Group entity with categories (Trip, Home, Event, etc.)
│   │   ├── expense.dart                   # Expense and ExpenseSplit with split modes
│   │   └── settlement.dart                # Settlement payments between two members
│   ├── services/
│   │   ├── storage_service.dart           # Offline JSON / SharedPreferences persistence
│   │   └── seed_data_service.dart         # Rich initial mock data for immediate demo
│   ├── utils/
│   │   ├── debt_simplifier.dart           # Min-cash-flow algorithm engine
│   │   ├── split_calculator.dart          # High-precision split calculator
│   │   └── currency_formatter.dart        # Number, date, and currency formatting
│   ├── state/
│   │   └── app_state.dart                 # Central state manager with auth & reactive getters
│   └── views/
│       ├── auth/
│       │   └── login_screen.dart          # Email login & 1-tap quick demo access
│       ├── home_screen.dart               # Main dashboard with 'You Get' / 'You Pay' & groups
│       ├── groups/
│       │   ├── group_detail_screen.dart   # 'Who Pays Who' visual flow & bill breakdown
│       │   └── create_group_dialog.dart   # Create group modal dialog
│       ├── expenses/
│       │   ├── add_expense_screen.dart    # Split a Bill with quick amount chips & split tabs
│       │   └── expense_detail_screen.dart # Breakdown per participant & receipt view
│       ├── settlements/
│       │   └── settle_up_dialog.dart      # Instant payment settlement dialog
│       └── activity/
│           └── activity_screen.dart       # Chronological audit log of all activities
test/
├── debt_simplifier_test.dart              # Unit tests for debt reduction algorithm
├── split_calculator_test.dart             # Unit tests for equal, exact, %, and share splits
├── app_state_test.dart                    # State mutations and settlement tests
├── widget_test.dart                       # Home screen & Login flow render tests
└── e2e_flow_test.dart                     # End-to-end interactive flow tests
```

## How to Run & Verify

### 1. Run Automated Tests
```powershell
flutter test
```
All 19 tests across 5 test suites pass with 0 errors.

### 2. Run Static Analysis
```powershell
flutter analyze
```
0 issues found.

### 3. Run Application Locally
- **Web (Chrome)**:
  ```powershell
  flutter run -d chrome
  ```
- **Windows Desktop**:
  ```powershell
  flutter run -d windows
  ```
- **Android / iOS Device**:
  ```powershell
  flutter run
  ```

### 4. Build Production Web Bundle
```powershell
flutter build web --release
```
Artifacts are generated in `build/web/`.

## Key Features & Child-Friendly UX
1. **Crystal-Clear Language**:
   - **"You Get"** 🟢 (Downward green arrow ↙️ "Money coming to you").
   - **"You Pay"** 🔴 (Upward coral arrow ↗️ "Money you need to pay").
   - **"All Settled Up!"** 🎉 (Zero balance).
2. **Visual "Who Pays Who" Flows**:
   - `[Avatar A] Person A ── $X.XX ──▶ [Avatar B] Person B` with 1-tap "Pay" action.
3. **Email Login & Quick Demo**:
   - Instant 1-tap "Quick Demo as Alex" or sign in with custom email.
   - Account switcher & sign-out in app bar.
4. **Fast Bill Splitting**:
   - Quick preset chips (`+$10`, `+$20`, `+$50`, `+$100`).
   - 1-tap equal split by default with 0 penny loss.
