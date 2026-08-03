# 💳 SpendWise - Flutter Expense Tracker App

**SpendWise** is a modern, cross-platform personal finance & expense tracking application built with **Flutter**, **Provider** state management, and **SQLite** local persistence.

---

## 🌟 Key Features

* **📊 Interactive Financial Analytics**: Visual category spending breakdowns using `fl_chart`.
* **💾 Local SQLite Database**: 100% offline, fast, and private data persistence using `sqflite`.
* **💰 Budget Tracking**: Set monthly limits per category with dynamic progress bars and over-budget warnings.
* **🔍 Search & Filter**: Filter transactions by title, category, or date range (`showDateRangePicker`).
* **🎨 Material 3 Design**: Dark/light adaptive theme, glassmorphic cards, and smooth micro-animations.
* **🇮🇳 INR (₹) Currency**: Customized for Indian Rupee financial tracking.

---

## 🏗️ Architecture & Tech Stack

* **Framework**: Flutter (Dart SDK ^3.5.0)
* **State Management**: Provider (`Provider`, `ChangeNotifier`)
* **Persistence**: SQLite (`sqflite`, `path`)
* **Analytics & Charts**: `fl_chart`
* **Formatting**: `intl`

```text
lib/
├── main.dart                      # App Entry & Theme Setup
├── models/
│   ├── expense.dart               # Expense Data Model
│   └── category.dart              # Expense Categories & Styling
├── services/
│   └── database_helper.dart       # SQLite Database Layer (CRUD)
├── providers/
│   └── expense_provider.dart      # Central State Management
├── screens/
│   ├── dashboard_screen.dart      # Overview & Analytics Dashboard
│   └── expense_list_screen.dart   # Transaction List & Search/Filter
└── widgets/
    ├── add_expense_bottom_sheet.dart  # Form to Add/Edit Expense
    ├── budget_progress_card.dart     # Monthly Category Budget Bars
    ├── expense_tile.dart             # Transaction List Item with Swipe-to-Delete
    ├── mobile_analytics_chart.dart   # Pie Chart Visualization
    └── set_budget_bottom_sheet.dart  # Form to Set Category Limits
```

---

## 🚀 Getting Started

### Prerequisites
* Flutter SDK (3.24.0 or higher)
* Android SDK (API 30+) or Chrome / Windows Desktop

### Installation & Execution

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-username/SpendWise.git
   cd SpendWise
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the application**:
   ```bash
   # Run on connected phone/emulator
   flutter run

   # Or run in release mode
   flutter run --release
   ```

---

## 📄 License
This project is open-source and available under the [MIT License](LICENSE).
