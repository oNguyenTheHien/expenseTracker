# ExpenseTracker SDD (SpecKit)

Status: Draft | Last updated: 2025-12-18
Source of truth: .spec-kit.yml (run `spec-kit generate` to refresh)

## Intent
- Capture a lightweight software design for the ExpenseTracker iOS app.
- Keep this file regenerable via SpecKit while allowing manual edits to the narrative sections.

## System Overview (current code)
- SwiftUI app entry at `ExpenseTrackerApp` → `ContentView`.
- UI is currently the Xcode template placeholder (globe image + greeting text).
- No networking, persistence, or domain models are implemented yet.

## Proposed User Flows (SDD)
- Add expense with amount, category, date, note.
- List expenses with filters (date range, category) and totals.
- Monthly summary with charts (planned).
- Basic settings (currency, theme) (planned).

## Architecture Notes
- Target: SwiftUI-first UI with simple state held in views; introduce observable stores when shared state emerges.
- Data layer to be added: local persistence first (e.g., Core Data / SQLite / JSON), optional remote sync later.
- Navigation: NavigationStack-driven; routes to be defined per feature once flows are added.

## Data Model (draft)
- Expense: id, amount, currency, category, note, createdAt, updatedAt.
- Category: id, name, icon/color token.
- Summary: period, total, breakdown by category.

## Interfaces & Integration
- Persistence: TBD (local-first); consider protocol-driven repository for swapability.
- Analytics: TBD; add once meaningful events exist.
- API: None yet; keep resource URLs centralized if introduced.

## Risks & Open Questions
- Storage choice and migration strategy once data model stabilizes.
- Currency handling and localization.
- Sync strategy if remote backend is added later.

## How to Refresh
- Install SpecKit (brew tap github/spec-kit && brew install spec-kit).
- Run `spec-kit generate --config .spec-kit.yml --output expensetracker/docs/specs/expense-tracker.sdd.md` from repo root.
- Review diffs and adjust narrative sections as needed.
