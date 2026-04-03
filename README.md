# FinanceAssignment — Personal Finance Companion

A SwiftUI personal finance companion app built for iOS 17+, using Core Data for local persistence.

## Features

### 1. Home Dashboard
- **Current balance** card with gradient design
- **Income & Expenses** summary cards
- **Monthly Savings Rate** progress bar
- **Spending Donut Chart** — tap slices to see category breakdowns (animated)
- **Recent Transactions** list with quick-add button
- **Empty state** shown when no transactions exist yet

### 2. Transaction Tracking
- Add, edit, delete transactions via Core Data
- Income & Expense types with 11 categories
- Filter by All / Income / Expense
- Search by title, category, or note
- Grouped by date (Today, Yesterday, date)
- Swipe-to-delete and swipe-to-edit gestures
- **Empty state** with prompt to add first transaction

### 3. Goal & Challenge Feature
- **Monthly Savings Goal** — track progress to a savings target
- **No-Spend Challenge** — count days without spending
- **Budget Limit** — set a per-category spending cap
- **Saving Streak** — build daily saving habits with streak counter
- **Spending Alert** — concept goal for overspend awareness
- Progress bars, streak badges, completion celebration
- **Empty state** with prompt to create first goal

### 4. Insights Screen
- **Week vs Last Week** comparison with % change indicator
- **Weekly Bar Chart** — 7-day spending visualization
- **Category Breakdown** with horizontal progress bars
- **Monthly Summary** — income, expenses, saved amount
- **Pattern Analysis** — highest category, most frequent, savings rate
- **Empty state** shown when no transaction data is available

## Tech Stack
- **SwiftUI** (iOS 17+)
- **Core Data** for local persistent storage (`NSPersistentContainer`)
- **@EnvironmentObject** for dependency injection across views
- **ObservableObject / @Published** for reactive UI updates
- No third-party dependencies

## Project Structure
```
FinanceAssignment/
├── App/
│   ├── FinanceAssignmentApp.swift         # @main entry, injects CoreData context
│   └── ContentView.swift           # TabView navigation (4 tabs)
├── Models/
│   ├── Transaction.swift           # Swift struct + init(from: TransactionEntity)
│   └── Goal.swift                  # Swift struct + init(from: GoalEntity)
├── CoreData/
│   ├── PersistenceController.swift # NSPersistentContainer setup & save helper
│   └── FinanceAssignment.xcdatamodeld/    # Core Data model (TransactionEntity, GoalEntity)
├── Services/
│   └── DataService.swift           # CRUD via NSFetchRequest & context.save()
├── Utilities/
│   └── AppStyles.swift             # Colors, ₹ formatter, View extensions
├── Components/
│   └── SpendingChartView.swift     # Animated donut chart (SliceData struct)
│   └── TransactionRowView.swift    # Reusable row + EmptyStateView
└── Views/
    └── HomeView.swift
    └── TransactionsView.swift
    └── AddTransactionView.swift
    └── GoalsView.swift
    └── AddGoalView.swift
    └── InsightsView.swift
```

## Core Data Schema

### TransactionEntity
| Attribute | Type    | Notes                          |
|-----------|---------|--------------------------------|
| id        | UUID    | Primary key                    |
| title     | String  |                                |
| amount    | Double  |                                |
| type      | String  | "Income" or "Expense"          |
| category  | String  | e.g. "Food", "Salary"          |
| date      | Date    |                                |
| note      | String  | Optional                       |

### GoalEntity
| Attribute     | Type    | Notes                          |
|---------------|---------|--------------------------------|
| id            | UUID    | Primary key                    |
| title         | String  |                                |
| type          | String  | e.g. "monthlySavings"          |
| targetAmount  | Double  |                                |
| currentAmount | Double  |                                |
| targetDate    | Date    | Optional                       |
| category      | String  | Optional, for budget goals     |
| isCompleted   | Boolean |                                |
| streakDays    | Int32   |                                |
| createdAt     | Date    |                                |

## Setup Instructions

1. Unzip and open `FinanceAssignment.xcodeproj` in **Xcode 15+**
2. Select a simulator or device (iPhone, iOS 17+)
3. Set your **Development Team** in Signing & Capabilities if running on a real device
4. Press **⌘R** to build and run
5. The app starts **empty** — add transactions and goals manually

> No mock data is pre-loaded. All data is stored persistently via Core Data.

## Assumptions
- Currency is displayed in **Indian Rupees (₹)**
- All data is local — no network or backend required
- Goals are updated manually (not auto-synced from transactions)
- Accent color is a teal/green tone; adjustable via `AccentColor` in `Assets.xcassets`
- App supports portrait and landscape orientations
