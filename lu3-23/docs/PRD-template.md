# [Project name]: PRD

Copy this template to `docs/PRD.md` in your team repository **after the problem statement is approved**. Replace every prompt with specific content. Keep the 14 sections. Store diagram or wireframe images in `docs/images/`.

## 1. Document info

- Project:
- Team:
- Sprint: 2
- Stack: Data Engineering & Analytics
- Authors:
- Mentor:
- Version: v1.0
- Status: Draft
- Date:
- Approved problem statement link:

## 2. Overview and background

In 3–5 lines, describe the approved problem, why it matters now, what users do today, and what is different or better in this plan.

## 3. Target users

Name 1–3 user types. For each, say what they do today, what is hard, and which decision or task this project supports.

## 4. Goals and success measures

Write 2–4 goals. Give each a measure and a target someone can check. These are planned results, not claimed test outcomes.

| Goal | Measure | Target |
|---|---|---|
| G1 | | |
| G2 | | |

## 5. Features and requirements

List 5–10 features with IDs. Must features are commitments for Weeks 3–5. Should features are useful after the Must work; Could features are optional.

| ID | Feature | Description | Priority (Must / Should / Could) |
|---|---|---|---|
| F1 | | | |

## 6. User stories and acceptance criteria

Repeat for **every Must** feature. Include 2–4 pass/fail checks. Name the starting data, action and exact result. Include a recovery check for the planned safe-rerun or bounded repair feature.

### [Feature ID and name]

As a [specific user], I want [action], so that [benefit].

- [ ] Given [fixture or state], when [action], pass if [observable result].
- [ ] Given [second condition], when [action], pass if [observable result].

## 7. Non-functional requirements

Write 3–5 specific requirements or limits. Consider local startup, permissions, performance, data reliability, accessibility and cost.

## 8. Scope

**In scope:** [features, date range and data boundaries].

**Out of scope:** [what is excluded and why]. Do not leave this list empty.

## 9. User flow and design

Show the core user journey with steps and a simple wireframe, screen list or flow diagram. For operator work, show the key data or recovery flow.

## 10. Tech stack and architecture

List the approved tools. Add a simple diagram from the two public sources to the reporting output. Describe the four required Data Engineering details:

1. **Data sources:** source link and terms, sample verified, key fields and grain, date and area, time zone or observation window, and how the sources align.
2. **Pipeline steps:** input check and loading, raw lineage, staging, analytics, validation and publication, dashboard output.
3. **Cadence:** when each source delivers versus when the job checks; what a successful run with no new data means.
4. **Data quality:** validation, duplicate handling, completeness and freshness, check before publication, failure behavior and recovery evidence.

Define the dashboard metric and how readers see what was included. Use synthetic fixtures for repeatable checks where live downloads are unsuitable.

## 11. Real-world exposure plan

Choose a route: real users, outside-campus feedback, or a hackathon or tech event. Say who it will reach, which week, and what they will try. Record findings only after the activity happens.

## 12. Milestones and weekly plan

| Week | Deliverables and feature IDs |
|---|---|
| 1–2 | Learning, problem statement, PRD review and approval |
| 3 | |
| 4 | |
| 5 | |

Place every Must feature in a build week and spread work across Weeks 3–5.

## 13. Risks, assumptions and open questions

- Risk 1 and response:
- Risk 2 and response:
- Assumption:
- Open question or decision to verify:

## 14. Change log

| Version | Date | What changed | Why |
|---|---|---|---|
| v1.0 | | First version | |
