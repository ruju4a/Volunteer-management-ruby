# Analytics Feature — Testing Flow

End-to-end flow: create event and assignment as admin → complete them → log in as volunteer → verify analytics.

---

## Prerequisites

- App running: `bin/rails server`
- Database migrated and seeded: `bin/rails db:migrate` and `bin/rails db:seed`
- At least one **volunteer** account (e.g. register at `/volunteer/register` or create via Volunteers → New volunteer). Note their **username** (e.g. `apple`, `banana`).

---

## Part 1: Admin — Create event and assignment

1. **Log in as admin**
   - Go to http://localhost:3000
   - Role: **Admin**, Username: `admin`, Password: `password123`
   - Click **Login**

2. **Create an event**
   - Click **Events** in the nav → **New event**
   - Fill in: Title (e.g. `Soup Kitchen`), Description, Location, **Event date** (e.g. today or a recent date), **Start time**, **End time**, **Required volunteers** (e.g. 2), Status: **open**
   - Click **Create event**
   - Note the event (e.g. “Soup Kitchen”) — you’ll use it for the assignment

3. **Create an assignment (link volunteer to event)**
   - Click **Assignments** → **New assignment**
   - **Volunteer:** choose the volunteer (e.g. apple)
   - **Event:** choose the event you just created (e.g. Soup Kitchen)
   - **Status:** **approved** (so they’re counted as assigned)
   - Leave **Hours worked** and **Date logged** blank for now
   - Click **Create assignment**

4. **Mark the event as completed**
   - Go to **Events** → click the event (e.g. Soup Kitchen) → **Edit**
   - Set **Event status** to **completed**
   - Save

5. **Mark the assignment as completed and log hours**
   - Go to **Assignments** → click the assignment (apple ↔ Soup Kitchen) → **Edit**
   - Set **Assignment status** to **completed**
   - Set **Hours worked** (e.g. `3`)
   - Set **Date logged** to the same date as the event’s **Event date**
   - Save

You now have one **completed** assignment with hours. Repeat steps 3–5 for another volunteer (e.g. banana) and the same or another event if you want more data for analytics.

---

## Part 2: Volunteer — Log in and check their side

6. **Log out (if still admin)**
   - Click **Logout** in the nav

7. **Log in as volunteer**
   - Go to http://localhost:3000
   - Role: **Volunteer**, Username: (e.g. `apple`), Password: (the one you set for that volunteer)
   - Click **Login**
   - You should land on the **Volunteer dashboard**

8. **Confirm volunteer sees their assignment**
   - Click **My assignments** (or **Assignments**)
   - You should see the completed assignment (e.g. Soup Kitchen, status Completed, hours 3)
   - Optional: open the volunteer’s profile (e.g. from dashboard or Volunteers list when logged in as admin) and confirm **Total hours** shows the logged hours (e.g. 3)

9. **Confirm volunteer cannot see analytics**
   - As volunteer, try to open http://localhost:3000/admin/analytics
   - You should be redirected to the **login** page (admin-only). Volunteers must not see the analytics page.

---

## Part 3: Admin — Check analytics

10. **Log in as admin again**
    - Role: **Admin**, Username: `admin`, Password: `password123`

11. **Open Analytics**
    - Click **Analytics** in the nav (or go to http://localhost:3000/admin/analytics)

12. **Check with no filters**
    - Leave all filters blank (or set a wide date range that includes the event date)
    - Click **Apply filters** (or just load the page)
    - **Volunteer Activity Summary:** volunteer (e.g. apple) with 1 event, total hours (e.g. 3), avg hours per event (e.g. 3.0)
    - **Event Participation Summary:** event (e.g. Soup Kitchen) with 1 volunteer, total hours (e.g. 3), avg hours per volunteer (e.g. 3.0)
    - **Top Volunteers (by hours / by events):** that volunteer should appear
    - **Low Participation:** that volunteer must **not** appear; only volunteers with **zero** completed assignments should be listed (e.g. bhargavi if they have no completed assignments)

13. **Check with filters**
    - **Date range:** set **Date from** and **Date to** to include the event’s date (same as **Date logged** / event date) → Apply. Same volunteer and event should still appear in the summaries.
    - **Event:** choose the event (e.g. Soup Kitchen) → Apply. Results should be limited to that event.
    - **Volunteer (optional):** choose one volunteer → Apply. Only that volunteer’s activity and that event (if they did it) should show.
    - **Top N:** set to 5 → Apply. Top sections should show at most 5 volunteers.

14. **Check empty / narrow filters**
    - Set a **date range** that does **not** include your event (e.g. last year) → Apply
    - **Volunteer Activity / Event Participation / Top Volunteers** should show “No data in scope” or “No completed volunteer activity in the selected scope”
    - **Low Participation** should still list only volunteers who have **never** completed any assignment (apple and banana should not appear if they have at least one completed assignment)

---

## Quick checklist

| Step | Action | What to verify |
|------|--------|----------------|
| 1–2 | Admin login, create event | Event exists, status can be set to completed later |
| 3–5 | Create assignment, complete event, complete assignment + hours | Assignment status = completed, hours and date logged set |
| 6–8 | Volunteer login, view assignments | Volunteer sees their completed assignment and hours |
| 9 | Volunteer opens /admin/analytics | Redirected to login (no access) |
| 10–12 | Admin opens Analytics, no filters | Volunteer in activity summary; event in participation summary; volunteer in top lists; volunteer not in low participation |
| 13 | Apply date/event/volunteer/top N filters | Results match filters |
| 14 | Apply date range that excludes event | Filtered sections empty; low participation still correct (no apple/banana if they have completed work) |

---

## Troubleshooting

- **“No completed volunteer activity in the selected scope”**  
  Only **completed** assignments with **hours worked** and (if used) **date_logged** in range are counted. Confirm the assignment is **completed**, the event is **completed**, and the date filter includes the event/date_logged date.

- **Volunteer appears in Low Participation**  
  Low participation = volunteers with **zero** completed assignments (overall, not filtered). If they still appear, they have no row in `volunteer_assignments` with `assignment_status = completed`. Check Assignments list as admin and edit the assignment to **completed** and save.

- **Can’t set assignment to completed**  
  The app only allows **completed** when the **event** is already **completed**. Mark the event completed first, then edit the assignment to completed and set hours.
