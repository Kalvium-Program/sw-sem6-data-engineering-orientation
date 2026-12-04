# Rain and Rides Review: Worked PRD

This is a classroom example. The problem statement is treated as approved for the exercise. This PRD is in review; the checks are planned, not completed.

## 1. Document info

Project: Rain and Rides Review. Team: Example Team 03. Sprint: 2. Stack: Data Engineering & Analytics. Authors: Asha and Dev (fictional). Mentor: Example Squad Mentor. Version: v1.0. Status: In review. Date: 8 June 2026 (illustrative).

## 2. Overview and background

The operations analyst needs a trustworthy wet/dry comparison for a monthly staffing review.
Today, in this example, the analyst checks trip files and station weather separately.
Missing trips can be read as a quiet day; a late correction can silently change a prior result.
The proposed report shows observed rides per eligible day, its exclusions and last successful publication, and preserves the last trusted report when a replacement fails.

## 3. Target users

- **Bike-share operations analyst:** reviews prior-month ride volumes before a staffing discussion. Currently compares separate files and cannot readily explain which dates entered each bar.
- **Pipeline operator:** supports the analyst. Currently checks source deliveries and corrections separately and needs a bounded way to repair and verify a past report.

## 4. Goals and success measures

| Goal | Measure | Target |
|---|---|---|
| G1. Make the monthly comparison reproducible | Compare the dashboard to SQL on the fixed synthetic review fixture | Both groups agree on total rides, eligible dates and average to two decimals |
| G2. Prevent incomplete deliveries from being reported as zero | Run the missing trip delivery fixture and inspect the status and active report | Coverage does not advance; the previous published report and its publication time stay unchanged |
| G3. Correct history without damaging neighbouring dates | Replay one corrected date and repeat the identical replay | The corrected date matches the replacement; neighbours stay unchanged; no duplicate report dates appear |

## 5. Features and requirements

| ID | Feature | Description | Priority |
|---|---|---|---|
| F1 | Load two sources | Load trip CSV and daily station JSON into PostgreSQL with source, run and coverage evidence. | Must |
| F2 | Build and check daily data | Validate and deduplicate trips; classify weather and retain one row per requested New York date. | Must |
| F3 | Publish a trusted comparison | Publish a tested report and show the comparison, coverage and publication time in Metabase. | Must |
| F4 | Schedule and recover | Schedule checks in Airflow and support safe reruns and a bounded historical correction. | Must |
| F5 | Local handoff | Supply Compose startup, fixture checks in CI, and a runbook a teammate can follow. | Must |
| F6 | Exclusion detail | Add a read-only table with the date and reason for each excluded day; the summary counts remain part of F3. | Should |
| F7 | Comparison export | Add a simple export of the already aggregated comparison, not raw records. | Could |

## 6. User stories and acceptance criteria

### F1. Load two sources

As a pipeline operator, I want traceable trip and weather inputs so that I can tell which delivery a report came from.

- Load the valid synthetic CSV and JSON fixture. Pass if each run record shows source, file identifier, hash, logical coverage window, input row count and outcome, and each loaded row can be traced to its run.
- Load the exact same delivery again. Pass if the same source and file hash are recognised and raw row count does not grow. A corrected delivery with changed bytes must be tracked as a new delivery, not treated as the same file.

### F2. Build and check daily data

As an analyst, I want one daily result per requested date so that the comparison neither loses dates nor counts records twice.

- Build the fixture containing a duplicate trip, an eligible zero-ride day and a missing trip delivery. Pass if a duplicate business key contributes one deterministic winner, the verified zero is retained, and the missing day is marked incomplete rather than counted as zero.
- Build the weather edge cases: 1.0 mm, zero with no trace, zero with trace, 0.6 mm, and failed or missing weather. Pass if classifications are wet, dry, trace, light and unknown respectively; the daily date key is unique and every requested date is represented.

### F3. Publish a trusted comparison

As an analyst, I want the comparison and its coverage on one dashboard so that I know what the numbers mean.

- On the ten-date synthetic fixture, pass if the dashboard and independent SQL both show wet `210 / 3 = 70.00`, dry `180 / 2 = 90.00`, and 5 of 10 dates eligible. The report states exclusions and shows the saved last successful publication time.
- With a saved good snapshot, inject a malformed required field that blocks the candidate. Pass if the failure is recorded, the published rows and last successful publication are unchanged, and the rejected delivery is not counted as zero rides.

### F4. Schedule and recover

As a pipeline operator, I want to repair one corrected date without changing unrelated dates or adding duplicates.

- Save the published rows for 4, 5 and 6 March in a separate synthetic correction fixture. On 5 March, trips `R1`, `R2` and `R3` were counted. The complete correction contains only `R1` and `R2`. After validation, replay only 5 March New York time. Pass if that date has 2 rides, `R3` no longer contributes, and the published daily rows for 4 and 6 March are unchanged.
- Replay that exact correction again. Pass if the resulting daily report rows and date-key counts are unchanged, with one row per date.
- Run a scheduled check when there is no new input. Pass if the recorded check can succeed but trip coverage and last successful publication do not advance.

### F5. Local handoff

As a pipeline operator, I want another teammate to validate and start the lab without private credentials so that it can be reviewed on a laptop.

- On a prepared machine with Docker Compose and the documented resources, start the project from a fresh clone with one Compose command. Pass if services are healthy and the local dashboard opens with synthetic data and a read-only reporting login.
- Run CI with the same committed synthetic inputs. Pass if Pytest and dbt checks succeed on the good fixture, and a deliberately invalid candidate fails its relevant check without live-source calls. Save the job output in the handoff notes.

## 7. Non-functional requirements

- Local startup uses approved tools and requires no paid service, cloud account or live secrets for fixture mode.
- The dashboard connects through a database role with read access to reporting views, not raw input tables or write access.
- A failed validation leaves published rows and publication status unchanged together.
- The dashboard labels both groups and units in text; the comparison is readable without relying on colour alone.

## 8. Scope

**In scope:** one completed NYC trip archive month (June 2025), one weather station, a daily report grain, bounded recovery, validated publication, and local operation. F6 and F7 are optional after the Must features pass.

**Out of scope:** live dispatch and next-day forecasts (the trip source is monthly); citywide street-level weather inference (one station is only an indicator); individual rider tracking and redistribution of raw trip extracts (not needed and not permitted by this plan); Kafka, Spark, Hadoop, or mandatory cloud services (outside this sprint).

## 9. User flow and design

1. The analyst opens a dashboard with the review month, last publication and eligible date counts at the top.
2. They read daily recorded rides and the two weather bars with the unit “rides per eligible day.”
3. They read the required exclusion summary and reconcile the bars against group totals and day counts in SQL. If the optional detail table is available, they can inspect the reasons by date. If the expected month is not published, they use the coverage label, not a zero.
4. The operator opens the run history, validates a corrected slice using the runbook, and checks the publication result before asking the analyst to review again.

## 10. Tech stack and architecture

```text
Citi Bike monthly CSV + NOAA station JSON
    → Python/Pandas validation and source run records
    → PostgreSQL raw → dbt staging → checked daily analytics
    → validated publication with coverage and status
    → Metabase (read-only reporting views)
Airflow schedules checks and bounded replays. Pytest and dbt fixture tests run in GitHub Actions.
Docker Compose runs the local stack; Git records the plan, reviews and changes.
```

| Source | Grain and fields | Delivery and checks |
|---|---|---|
| [Citi Bike NYC trip archive](https://citibikenyc.com/system-data), June 2025 | One trip; use `ride_id`, `started_at` and source lineage. Use the NYC archive, not the separate Jersey City archive. | Monthly archive. Verify the full delivery and actual report-date coverage before publishing. The checked CSV sample has `started_at` without an offset; document and verify its source timezone and the handling of ambiguous local timestamps before a real run. Follow the [data-sharing policy](https://citibikenyc.com/data-sharing-policy); do not redistribute the raw extract. |
| [NOAA Daily Summaries](https://www.ncei.noaa.gov/access/services/data/v1), Central Park station `USW00094728` | One date at the named station; use `DATE`, `PRCP`, `PRCP_ATTRIBUTES` and station ID. The sample request uses `units=metric`. | Daily observations may be corrected later. Validate date coverage, units and measurement/quality flags using the [GHCN-Daily documentation](https://www.ncei.noaa.gov/pub/data/ghcn/daily/readme.txt). The sample has both plain zero and trace flagged `T` with `0.0`. Verify how the observation window aligns with New York report dates. |

**Cadence:** Airflow checks daily for newly available or corrected inputs. The trip archive is monthly, so a successful check is not proof of a new complete day or month. Accepted corrections produce a new validated snapshot only after the relevant tests pass. The dashboard reports verified coverage, not the scheduler time.

**Quality gates:** Check schema, source counts, duplicate IDs and date grain; quarantine malformed rows with a reason; preserve missing or invalid weather as unknown; verify trip delivery completeness; check one row per requested date and reconcile the two weather groups. Keep raw lineage and separate staged results. If the candidate fails publication checks, keep the last trusted result and status. CI uses synthetic data only.

**Metric rule:** Start-date trips grouped in `America/New_York`; wet is valid precipitation at least 1.0 mm without trace; dry is valid observed zero without trace. Exclude trace, light and unknown from the comparison. For each group, divide recorded rides by eligible complete dates in that group, including verified zero-ride dates. Display no average if there are no eligible dates. One station and an observed comparison do not establish a causal effect.

## 11. Real-world exposure plan

Route: feedback from outside campus. In Week 4 the team will request a walkthrough with a local shared-mobility operations practitioner. Ask them to read the two bars, identify excluded dates and tell us whether they can explain the date window and publication time. Record the actual feedback and one decision in the tracking tool without personal details. No feedback or access is claimed yet.

## 12. Milestones and weekly plan

| Week | Deliverable |
|---|---|
| 1–2 | Learn the tools. Submit the problem statement early, then seek PRD approval. Verify archive scope, field meaning and terms before committing to a live read. |
| 3 | F1 and F2: source contracts, initial verified fixture loads, dbt daily model and edge tests. |
| 4 | F3 and F4: show the two bars and status, rehearse failure and bounded recovery, request outside feedback. |
| 5 | F5: a teammate follows startup and recovery instructions; show CI and run evidence. F6 and F7 only if Must features are ready. Showcase the checked report. |

## 13. Risks, assumptions and open questions

- **Risk:** a monthly trip archive has not arrived or is replaced. **Plan:** record delivery identity and verified coverage; keep the prior snapshot and use synthetic data for repeatable tests.
- **Risk:** valid numeric zero can mean trace when flags are ignored. **Plan:** check the attribute encoding before computing the metric, and test both zero cases.
- **Risk:** trip archive volume exceeds a student machine's resources. **Plan:** stream source input in chunks, keep the demo fixture small, and check the resource budget before attempting the full month.
- **Assumption:** the sources remain available under their current access terms. The team will verify this before each live pull.
- **Open question:** confirm the precise source time interpretation and document the weather observation-window limitation before using real dates in a report. If that match cannot be defended, do not make a real comparison from those inputs.

## 14. Change log

| Version | Date | What changed | Why |
|---|---|---|---|
| v1.0 | 8 June 2026 | First classroom draft | Agree on scope and evidence before implementation. |
