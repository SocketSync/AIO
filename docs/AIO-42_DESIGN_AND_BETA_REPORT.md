# AIO-42 — Design Financial Simulator Flow & Prepare Beta Testing Form

**Project:** FinWise (`SocketSync/AIO`) | **Target audience:** UTM students
**Ticket:** AIO-42

## 1. Executive Summary & Objectives

AIO-42 delivers two design-phase deliverables:

1. **High-Fidelity Figma Wireframe Specification** — What-If Scenario Simulator flow (entry, baseline auto-fill, variable adjustment, before/after comparison, reset/apply CTAs) for dual-platform parity (Flutter mobile portrait + HTML web/desktop widescreen).
2. **Beta Testing Google Form Blueprint** — 10–15 question, ~3–5 minute questionnaire targeting UTM students with task-based testing instructions.

Objectives: define a single platform-agnostic simulator flow; establish realistic UTM-student scenarios (dining budget, rent/installment, part-time income/allowance) with RM currency formatting; provide a ready-to-copy Google Form questionnaire.

> `docs/DESIGN_SYSTEM.md` not present; design-token references are placeholders to be mapped once available.

## 2. What-If Scenario Simulator Flow & Dual-Platform Specification

### 2.1 User Flow

```mermaid
flowchart TD
    A[Entry Point: Simulator Tab] --> B[Baseline Auto-Fill from History]
    B --> C{History exists?}
    C -- Yes --> D[Populate income, fixed expenses, savings]
    C -- No --> E[Empty State: manual entry prompt]
    D --> F[What-If Variable Adjustment]
    E --> F
    F --> G[Before vs. After Comparison Chart]
    G --> H{Projected balance >= 0?}
    H -- Yes --> I[Apply CTA enabled]
    H -- No --> J[Deficit Warning State]
    J --> K[Reset Variables CTA]
    I --> L[Apply scenario to plan]
    K --> F
    L --> M[Confirmation + back to baseline]
```

Steps: Entry Point -> Baseline Auto-Fill -> What-If Variable Adjustment -> Before vs. After Comparison Chart -> Reset / Apply CTA.

### 2.2 Dual-Platform Parity

| Aspect | Flutter Mobile (Portrait) | HTML Web/Desktop (Widescreen) |
|---|---|---|
| Layout | Single column, scrollable | Two-column: controls left, chart right |
| Navigation | Bottom navigation bar | Top nav / sidebar |
| Controls | Full-width sliders + numeric input | Compact sliders + inline inputs |
| Chart | Stacked vertical (before/after) | Side-by-side horizontal comparison |
| Shared rules | RM formatting, color tokens, empty/deficit/loading/error states, identical calculation logic |

Shared: currency always `RM X,XXX.XX`; primary/warning/success colors from tokens; identical state machine on both platforms.

### 2.3 Key Parameters & Presets

1. **Daily Dining Budget** — reduce dining spend RM 5–15/day; preset "Cut Kopi & Lunch" (−RM 200/mo).
2. **Extra Rent / Installment** — add monthly rent increase; preset "New Room Rent +RM 150/mo".
3. **Part-Time Income / Allowance** — add side income; preset "Part-Time Tutoring +RM 400/mo".

Parameters: monthly income (RM), fixed expenses (RM), variable expenses (RM), savings target (RM), scenario delta (RM).

### 2.4 Core Calculation Logic

- `projectedIncome = baselineIncome + incomeDelta`
- `projectedExpenses = baselineExpenses + expenseDelta`
- `projectedBalance = projectedIncome - projectedExpenses`
- `savingsDelta = projectedBalance - baselineBalance`

All in RM; negative `projectedBalance` triggers Deficit/Warning state.

### 2.5 Required UI States & Edge Cases

- **Default** — baseline populated, variables at zero, chart shows baseline only.
- **Empty State** — no history; prompt manual entry or import.
- **Deficit / Warning State** — projected balance < 0; red warning banner + disable Apply (or require confirmation).
- **Loading** — skeleton placeholders while fetching baseline.
- **Error** — fetch/calc failure; retry button + error message.

### 2.6 Figma Handoff Checklist & Design Tokens

- [ ] Frames for mobile (360x800) and desktop (1440x900).
- [ ] Component library: sliders, inputs, chart, banners, CTAs.
- [ ] Auto-layout & responsive constraints documented.
- [ ] Prototype links for Empty/Deficit/Loading/Error states.
- [ ] Design tokens mapped to `docs/DESIGN_SYSTEM.md` (color, typography, spacing, radius) — pending file creation.

## 3. Beta Testing Google Form Questionnaire Plan

### 3.1 Target Demographic & Constraints

- **Target:** UTM students (undergraduate/postgraduate).
- **Constraints:** 10–15 questions, ~3–5 minutes.
- **Task-Based Testing:** Complete one What-If task in the Figma prototype before rating (e.g., "Reduce daily dining budget by RM 10 and check projected balance").

### 3.2 Structured Question List (English, ready to copy)

**Section A — Demographics**
1. Age (short answer, number) — Required
2. Study level (MCQ: Undergraduate / Postgraduate / Other) — Required
3. Faculty (Dropdown, UTM faculties) — Required
4. Monthly allowance/income range (MCQ: <RM 500 / RM 500–1000 / RM 1000–2000 / >RM 2000) — Required

**Section B — Daily Financial Pain Points**
5. How often do you track expenses? (MCQ: Never / Rarely / Sometimes / Often / Always) — Required
6. Biggest financial pain point (Checkboxes: Dining / Rent / Transport / Subscriptions / Savings / Other) — Required
7. Have you used a budgeting app before? (MCQ: Yes / No) — Required

**Section C — Task-Based UI/UX Rating (1–5 Likert)**
8. I found the What-If simulator easy to understand. (Likert 1–5) — Required
9. The before/after comparison chart was clear. (Likert 1–5) — Required
10. Mobile experience felt as complete as web. (Likert 1–5) — Required
11. RM currency formatting was clear and consistent. (Likert 1–5) — Required

**Section D — Open-Ended Feedback**
12. What confused you most during the task? (Paragraph) — Optional
13. Which scenario preset would you use most? (MCQ: Dining / Rent / Income / Other) — Optional
14. Any suggestions to improve the simulator? (Paragraph) — Optional
15. Would you use FinWise regularly? (MCQ: Yes / Maybe / No) — Optional

### 3.3 Required Fields & Branching Logic

- Required: Q1–Q11.
- Branching: If Q6 includes "Other", show follow-up "Please specify" (short answer).
- Optional open-ended questions (Q12, Q14) placed last to reduce drop-off.

## 4. Acceptance Criteria (Definition of Done) & Next Steps

### Definition of Done Checklist

- [ ] Figma prototype link (mobile + desktop frames) shared with team.
- [ ] Google Form link created with all questions and branching.
- [ ] Dry run completed with >= 3 UTM student testers.
- [ ] Feedback consolidated and design iterations documented.
- [ ] Team handoff: Flutter + Web devs briefed on parity spec.

### Next Steps

1. Create Figma frames per handoff checklist.
2. Build Google Form from question list.
3. Recruit UTM student beta testers.
4. Run dry run and iterate.

### External Links (fill in when ready)

- **Figma Prototype URL:** _TBD_
- **Google Form Share Link:** _TBD_
