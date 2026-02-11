# Code Breakdown — What Actually Happens (Simple Terms)

This doc explains the code that was added for Person C’s part: what each file does and how a request becomes a page.

---

## 1. Routes (`config/routes.rb`) — “Which URL goes to which screen?”

Routes map **URLs** to **controller actions**. When someone visits a URL, Rails uses routes to decide which controller and action to run.

| What you wrote | What it does in plain English |
|----------------|--------------------------------|
| `get "volunteer_dashboard", to: "volunteer_dashboard#index", as: :volunteer_dashboard` | URL `/volunteer_dashboard` → run `VolunteerDashboardController#index`. Name for links: `volunteer_dashboard_path`. |
| `get "admin/dashboard", ...` | URL `/admin/dashboard` → run `AdminDashboardController#index`. Name: `admin_dashboard_path`. |
| `resources :volunteers` | One line that creates 7 URLs for volunteers: list, show one, new form, create, edit form, update, delete. Same idea for `:events` and `:assignments`. |
| `root "volunteer_dashboard#index"` | Visiting `/` (home) runs the volunteer dashboard index. |

So: **routes = “for this URL, run this controller action.”**

---

## 2. Controllers — “The brain: get data and choose the view”

A controller **handles one resource** (e.g. volunteers). Each **action** is one “page” or one “thing that happens” (like saving a form).

### VolunteersController (same pattern as Events and Assignments)

| Part | What it does |
|------|----------------|
| `before_action :set_volunteer, only: %i[show edit update destroy]` | Before show/edit/update/destroy, run `set_volunteer` so `@volunteer` is loaded. Avoids repeating “find this volunteer” in every action. |
| `def index` | **List page.** Load all volunteers into `@volunteers`. Rails then renders `views/volunteers/index.html.erb`. |
| `def show` | **One volunteer.** `@volunteer` is already set. Renders `views/volunteers/show.html.erb`. |
| `def new` | **New form.** Create an empty `Volunteer.new` and put it in `@volunteer`. Renders `views/volunteers/new.html.erb`. |
| `def create` | **Form submitted (new).** Build a volunteer from the form (`volunteer_params`). If save works → redirect to that volunteer’s show page with a notice. If validations fail → show the new form again with errors. |
| `def edit` | **Edit form.** `@volunteer` is already set. Renders `views/volunteers/edit.html.erb`. |
| `def update` | **Form submitted (edit).** Update `@volunteer` from the form. Success → redirect to show. Failure → show edit form again with errors. |
| `def destroy` | **Delete.** Destroy `@volunteer`, then redirect to the list of volunteers. |
| `set_volunteer` | Load the volunteer whose id is in the URL (`params[:id]`) into `@volunteer`. |
| `volunteer_params` | Only allow safe fields from the form (full_name, email, username, etc.). So users can’t submit extra params we don’t expect. |

So: **controller = “for this action, load the right data and then either render a view or redirect.”**

---

## 3. Views — “What the user actually sees”

Views are **templates**: HTML plus Ruby. `<% ... %>` runs Ruby without printing. `<%= ... %>` runs Ruby and **prints** the result into the HTML.

### Volunteers index (`app/views/volunteers/index.html.erb`)

| Code | What it does |
|------|----------------|
| `<%= link_to "New volunteer", new_volunteer_path %>` | A link: text “New volunteer”, URL = `new_volunteer_path` (e.g. `/volunteers/new`). |
| `<% @volunteers.each do \|volunteer\| %>` | Loop over every volunteer in `@volunteers`. |
| `<%= volunteer.full_name %>` | Print this volunteer’s full name in the table. |
| `<%= link_to "Show", volunteer %>` | Link to this volunteer’s show page (Rails turns `volunteer` into the right URL). |
| `<%= button_to "Remove", volunteer, method: :delete, ... %>` | A button that sends a DELETE request to remove this volunteer; “Are you sure?” confirmation. |

So: **index view = “show a table of all volunteers and links to show / edit / remove.”**

### Volunteers form (`_form.html.erb`)

| Code | What it does |
|------|----------------|
| `<%= form_with model: volunteer, local: true do \|form\| %>` | Build a form for this `volunteer` (new or existing). Rails sets the URL and method (POST for new, PATCH for edit). |
| `<% if volunteer.errors.any? %>` | If the model had validation errors (e.g. from create/update), show them. |
| `form.label :full_name` / `form.text_field :full_name` | Label and input for “Full name”. Same idea for email, username, password, etc. |
| `volunteer.persisted? ? "Leave blank..." : "Required..."` | If we’re editing, say “leave blank to keep current”; if we’re creating, say “required.” |
| `form.submit` | Submit button. |

So: **form = “one form for both new and edit; show errors if save failed.”**

---

## 4. Dashboards — “A wrapper and a home page”

### VolunteerDashboardController

- One action: `index`.
- `layout "volunteer_dashboard"` means: when you render the view, wrap it in the **layout** `volunteer_dashboard.html.erb` (header + nav + your page content).

### Layout `volunteer_dashboard.html.erb`

- **Header:** “Volunteer Dashboard” and a nav bar.
- **Nav links:** Dashboard, Events, My assignments, Admin area. Each `link_to` uses a path helper (`volunteer_dashboard_path`, `events_path`, etc.).
- **`<%= yield %>`** | This is where the **current page’s content** is inserted (e.g. the content of `volunteer_dashboard/index.html.erb`).

So: **dashboard = “same header/nav on every volunteer page; the main content changes per page.”** Same idea for the admin dashboard and its layout.

---

## 5. AssignmentsController — “Same pattern, different model”

- Uses the **model** `VolunteerAssignment` but the **URL** is `/assignments` (via `resources :assignments`).
- `assignment_params` uses `params.require(:volunteer_assignment)` because the form is for a `VolunteerAssignment` (Rails names the param key from the model).
- `includes(:volunteer, :event)` on index: load assignments and their volunteer and event in one go, so the list doesn’t hit the DB per row.

So: **assignments = same CRUD pattern as volunteers/events, with dropdowns for volunteer and event and a custom param key.**

---

## 6. Request flow (one example)

**User clicks “New volunteer” and submits the form:**

1. **Click “New volunteer”** → Browser goes to `GET /volunteers/new`.
2. **Routes** → Rails runs `VolunteersController#new`.
3. **Controller** → `@volunteer = Volunteer.new`, then render `volunteers/new.html.erb`.
4. **View** → Renders the form partial; form’s action is `POST /volunteers`.
5. **User fills form and submits** → Browser sends `POST /volunteers` with the form data.
6. **Routes** → Rails runs `VolunteersController#create`.
7. **Controller** → `Volunteer.new(volunteer_params)`, then `save`. If OK → `redirect_to @volunteer` (show page). If validation fails → `render :new` (form again with errors).
8. **Browser** → Either the new volunteer’s show page or the new form with error messages.

Same flow applies to Events and Assignments: **URL → route → controller action → load/save data → render view or redirect.**

---

## Quick reference

| Layer | Role |
|-------|------|
| **Routes** | Map URL + HTTP method → controller + action. |
| **Controller** | Run one action: load/save data, then `render` a view or `redirect_to` a URL. |
| **Views** | HTML + ERB: use `@variables` from the controller to build the page. |
| **Layout** | Wrapper (header, nav, footer) around the view; `yield` is where the view content goes. |
| **Model** | (Already existed.) Data and validations; controller uses it to `.find`, `.new`, `.save`, `.update`, `.destroy`. |

If you want, we can go through one specific file (e.g. only `volunteers_controller.rb` or only `_form.html.erb`) line by line next.
