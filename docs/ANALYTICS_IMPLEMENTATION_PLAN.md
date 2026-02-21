# Analytics Feature — Implementation Plan (No Code Yet)

This document describes exactly what will be built so you can review before any changes are made.

---

## 1. What Will Be Built

### 1.1 Volunteer Activity Summary (admin only)

- **Total number of events** each volunteer has participated in (count of **completed** assignments in scope).
- **Total hours worked** by each volunteer (sum of `hours_worked` on completed assignments).
- **Average hours per event** per volunteer: `total_hours / events_count` (0 if no events).

**Scope:** Only **completed** `VolunteerAssignment` records. All counts/sums computed in the controller (or a service) from the DB — no new stored columns.

---

### 1.2 Event Participation Summary (admin only)

- **Number of volunteers** assigned to each event (count of completed assignments per event).
- **Total volunteer hours** logged for each event (sum of `hours_worked` per event).
- **Average hours per volunteer** per event: `total_hours / volunteers_count` (0 if none).

**Scope:** Same — only completed assignments, computed dynamically.

---

### 1.3 Top Volunteers (admin only)

- **Top N** volunteers (e.g. N = 5 or 10, configurable via param) by:
  - **Total hours worked**, and separately
  - **Number of events participated in** (completed assignments count).
- Two lists (or two tabs/sections): “Top by hours” and “Top by events”.

**Scope:** Same completed-assignment scope; then sort and take first N.

---

### 1.4 Low Participation Detection (admin only)

- List volunteers who have **no completed assignments** (in the current filter scope).
- If no date/event/volunteer filter is applied: “volunteers who have never participated” (0 completed assignments ever).
- If filters are applied: volunteers with 0 completed assignments in that scope.

**Scope:** Volunteers; participation is measured only via completed assignments.

---

## 2. Constraints & Rules (How They Will Be Enforced)

| Rule | How it will be implemented |
|------|----------------------------|
| Analytics computed dynamically | All numbers from queries/aggregations on `VolunteerAssignment` (and joined tables). No new columns storing precomputed analytics. |
| Only completed assignments | Every query will use `VolunteerAssignment.completed` (enum status completed). |
| Volunteers cannot see other volunteers’ analytics | Analytics controller will be **admin-only** (`before_action :require_admin`). Volunteers will have no route to this page. (If later you add “My stats” for a volunteer, that would only show `current_user` data.) |
| Admins can filter by date range, event, volunteer | Filter params: `date_from`, `date_to`, `event_id`, `volunteer_id`. All analytics queries will restrict to completed assignments matching these filters. |

---

## 3. Filtering Logic (Detail)

- **Base set:** `VolunteerAssignment.completed` (only completed assignments).
- **Date range:** Filter by `date_logged` when present; if `date_logged` is nil, use `event.event_date` so that assignments are included by event date. So: “show completed assignments where (date_logged in [date_from, date_to] OR (date_logged is null AND event_date in [date_from, date_to]))”.
- **Event:** Restrict to `event_id = params[:event_id]`.
- **Volunteer (optional):** Restrict to `volunteer_id = params[:volunteer_id]`.
- All four analytics sections will use this **same filtered set** of completed assignments (and then group by volunteer or by event as needed).
- **Low participation:** “Volunteers with zero completed assignments in the filtered set.” So if filters are applied, low participation is relative to that scope (e.g. “volunteers with no completed assignments in this date range”).

---

## 4. Files to Add

| File | Purpose |
|------|---------|
| `app/controllers/admin/analytics_controller.rb` | Admin-only controller. Single action (e.g. `index`) that applies filters, runs queries, sets instance variables for the four sections, renders the analytics page. |
| `app/views/admin/analytics/index.html.erb` | Analytics page: filter form (date range, event dropdown, volunteer dropdown optional) and four sections: Volunteer Activity Summary (table), Event Participation Summary (table), Top Volunteers (by hours + by events), Low Participation (list). |
| (Optional) `app/services/analytics_service.rb` | Optional: move query/aggregation logic out of the controller into a service that returns hashes/structs for each section. Keeps controller thin. |

---

## 5. Files to Change

| File | Change |
|------|--------|
| `config/routes.rb` | Add admin analytics route, e.g. `get "admin/analytics", to: "admin/analytics#index", as: :admin_analytics` (inside a scope/namespace for admin if you prefer). |
| `app/views/layouts/admin_dashboard.html.erb` (or admin nav partial) | Add a link to “Analytics” (e.g. `admin_analytics_path`) so admins can open the analytics page from the dashboard. |
| No changes to | `Volunteer`, `Event`, `VolunteerAssignment` models for stored analytics (only possibly a scope like `in_date_range` on `VolunteerAssignment` for reuse). No DB migrations. |

---

## 6. Data Flow (Conceptual)

1. Admin opens `/admin/analytics`.
2. Optional: submits filters (date_from, date_to, event_id, volunteer_id).
3. Controller (or service) builds base relation: `VolunteerAssignment.completed` then applies:
   - date range on `date_logged` / `event.event_date`,
   - `event_id` if present,
   - `volunteer_id` if present.
4. From that relation:
   - **Volunteer Activity Summary:** Group by `volunteer_id`, count assignments, sum `hours_worked`, compute avg.
   - **Event Participation Summary:** Group by `event_id`, count volunteers, sum `hours_worked`, compute avg.
   - **Top Volunteers:** Use the same per-volunteer aggregates; sort by total hours (desc) and take N; sort by event count (desc) and take N.
   - **Low Participation:** All volunteers (or volunteers in scope) who have no completed assignment in the filtered set.
5. Controller sets `@volunteer_activity`, `@event_participation`, `@top_by_hours`, `@top_by_events`, `@low_participation` (or a single `@analytics` hash).
6. View renders the form and the four sections.

---

## 7. Top N and Defaults

- **Top N:** Request param `top_n` (e.g. default 10). Used for both “top by hours” and “top by events.”
- **Date range:** If not provided, no date filter (all completed assignments in scope of event/volunteer filters).

---

## 8. Edge Cases to Handle in Code

- No completed assignments: show empty tables/lists, not errors.
- Division by zero: when computing “average hours per event” or “average per volunteer,” use 0 if count is 0.
- `date_logged` nil: include assignment in date filter using `event.event_date` (as above).
- Volunteer filter: when “filter by volunteer” is set, Event Participation Summary shows only events that volunteer participated in; Volunteer Activity Summary shows at most one volunteer; Top N may show only that volunteer if N >= 1.

---

## 9. Access Control Summary

- **Route:** Only under admin (e.g. `/admin/analytics`).
- **Controller:** `before_action :require_admin` (same as admin dashboard).
- **Volunteers:** No link and no route to this page; they cannot see analytics for other volunteers.

---

## 10. What Will Not Be Done in This Plan

- No new database columns or migrations for analytics.
- No “export to CSV” in this plan (can be added later).
- No volunteer-facing “my analytics” page (can be added later; would only show current_user’s own stats).

---

If this plan matches what you want, the next step is to implement it (routes, controller, optional service, view, and nav link). No code has been written yet; this is the blueprint.
