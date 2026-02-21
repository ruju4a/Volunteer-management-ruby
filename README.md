# Volunteer Management System

CSC/ECE 517 Spring 2026 — Program 2 (group project).

## Ruby version

- **3.4.x** (see `.ruby-version`; e.g. 3.4.5 or 3.4.8)

## System dependencies

- Ruby 3.4.x
- Bundler
- SQLite3

## Setup

1. Clone the repo and `cd` into the project directory.
2. Install Ruby (e.g. via rbenv): `rbenv install` (if using rbenv).
3. Install dependencies:
   ```bash
   bundle install
   ```
4. Create and migrate the database:
   ```bash
   bin/rails db:create
   bin/rails db:migrate
   ```
5. (Optional) Seed data: `bin/rails db:seed`

## Running the app

```bash
bin/rails server
```

Then open [http://localhost:3000](http://localhost:3000).

- **Root** → Login page (`/`)
- **Volunteer dashboard** → [http://localhost:3000/volunteer_dashboard](http://localhost:3000/volunteer_dashboard)
- **Admin dashboard** → [http://localhost:3000/admin/dashboard](http://localhost:3000/admin/dashboard)
- **Scaffold CRUD** → `/volunteers`, `/events`, `/assignments`

## How to access key functionality

1. Volunteer sign up for an event
   - Log in as a volunteer.
   - Go to the **Events** page (`/events`).
   - In the event row, click the **Sign Up** button in the **Action** column.

2. Volunteer withdraw from an event
   - Log in as a volunteer.
   - Go to the **Assignments** page (`/assignments`).
   - In your assignment row, click **Withdraw** (next to **Show**).

3. Admin create a new event
   - Log in as an admin.
   - Go to the **Events** page (`/events`).
   - Click **New event**.

4. Admin log volunteer hours
   - Log in as an admin.
   - Go to the **Assignments** page (`/assignments`).
   - In **Assignments By Status**, open the assignment and click **Edit**.
   - Enter **Hours Worked** and **Date Logged**, then save.
   - Note: hours/date logging is supported for completed assignments (after event completion).

## Running the test suite

```bash
bin/rails test
```

Or: `bundle exec rails test`

## Project structure (high level)

- **Models:** `Volunteer`, `Admin`, `Event`, `VolunteerAssignment`
- **Scaffolds (basic CRUD):** Volunteers, Events, Assignments
- **Layouts:** Volunteer dashboard, Admin dashboard
- **Auth:** Sessions (login/logout), volunteer registration

## Configuration

- Database: `config/database.yml` (default SQLite)
- Credentials: `config/credentials.yml.enc`

## Deployment

The app includes Docker and [Kamal](https://kamal-deploy.org) configuration. See `config/deploy.yml` and the [Kamal docs](https://kamal-deploy.org) for deployment steps.
