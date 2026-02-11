# Volunteer Management System

CSC/ECE 517 Spring 2026 — Program 2 (group project).

## Ruby version

- **3.4.8** (see `.ruby-version`)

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

- Start the server:
  ```bash
  bin/rails server
  ```
- Open [http://localhost:3000](http://localhost:3000). The root path shows the **Volunteer Dashboard**.
- **Volunteer dashboard:** [http://localhost:3000/volunteer_dashboard](http://localhost:3000/volunteer_dashboard)
- **Admin dashboard:** [http://localhost:3000/admin/dashboard](http://localhost:3000/admin/dashboard)
- Scaffold CRUD: `/volunteers`, `/events`, `/assignments`

## Running the test suite

```bash
bin/rails test
# or
bundle exec rails test
```

## Project structure (high level)

- **Models:** `Volunteer`, `Admin`, `Event`, `VolunteerAssignment`
- **Scaffolds (basic CRUD):** Volunteers, Events, Assignments
- **Layouts:** Volunteer dashboard, Admin dashboard
- **Routes:** Root → volunteer dashboard; `/admin/dashboard` → admin dashboard; resources for volunteers, events, assignments

## Configuration

- Database: `config/database.yml` (default SQLite)
- Credentials: `config/credentials.yml.enc`

## Deployment

- The app includes Docker and [Kamal](https://kamal-deploy.org) configuration for containerized deployment. See `config/deploy.yml` and the [Kamal docs](https://kamal-deploy.org) for deployment steps.

## Contributing / group roles

- **Person A:** (fill in)
- **Person B:** (fill in)
- **Person C:** Scaffold (volunteers, events, assignments), volunteer/admin dashboard layout, README skeleton, GitHub Issues for rubric items.
