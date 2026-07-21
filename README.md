# Dental Platform

Rails 8 candidate onboarding for a dental recruitment platform. Candidates upload a CV, the system extracts structured profile data (optionally with Anthropic Claude), and candidates review and complete their profile before recruiters are notified.

## Features

- **Two-step onboarding**
  1. CV upload (PDF / DOC / DOCX, configurable max size, default 25 MB)
  2. Profile review & completion with nested education, work experience, languages, and skills
- **Background CV parsing** via `ParseCandidateCvJob`
- **AI structuring** with Anthropic Claude when `ANTHROPIC_API_KEY` is set; safe heuristic fallback otherwise
- **Conditional form fields** (BIG registration, salary / percentage, skills by job function)
- **Private CV downloads** — streamed only to the owning candidate or staff (admin / recruiter)
- **Staff notifications** when a profile is submitted
- **Public signup for candidates only**; admins and recruiters are seeded
- **Admin dashboard** listing completed candidate profiles

## Stack

- Ruby on Rails 8.1, PostgreSQL, Hotwire (Turbo / Stimulus)
- Devise + Pundit
- Active Storage (CV files)
- Solid Queue / Active Job
- ViewComponent
- Tailwind CSS

## Setup

```bash
bundle install
cp .env.example .env   # then edit .env — see Anthropic section below
bin/rails db:prepare
bin/rails db:seed
bin/dev
```

App: [http://localhost:3000](http://localhost:3000)

### Seeded staff accounts

| Role      | Email                 | Password (default) |
|-----------|-----------------------|--------------------|
| Admin     | `admin@dental.test`   | `password123`      |
| Recruiter | `recruiter@dental.test` | `password123`    |

Override the password with `SEED_STAFF_PASSWORD`. Candidates register at `/users/sign_up`.

### System dependencies for CV text extraction

| Format | Tool |
|--------|------|
| PDF    | `pdftotext` (poppler) |
| DOCX   | `unzip` |
| DOC    | LibreOffice (`libreoffice` / `soffice`) headless |

## Environment variables

Copy `.env.example` to `.env` and set:

| Variable | Required | Description |
|----------|----------|-------------|
| `ANTHROPIC_API_KEY` | For AI parsing | Anthropic API key used by `CvStructuringService` |
| `ANTHROPIC_MODEL` | No | Model id (default `claude-sonnet-4-6`) |
| `MAX_CV_SIZE_MB` | No | Max upload size in MB (default `25`) |
| `SEED_STAFF_PASSWORD` | No | Password for seeded admin/recruiter users |

You can also store the key in Rails credentials instead of env:

```bash
bin/rails credentials:edit
# anthropic:
#   api_key: sk-ant-...
```

`CvStructuringService` reads `ENV["ANTHROPIC_API_KEY"]` first, then `credentials.dig(:anthropic, :api_key)`.

> **Note:** `.env` is gitignored. Commit only `.env.example`. Export the variables in your shell, use a dotenv loader, or set them in your process manager / Kamal secrets so Rails can see them.

## AI CV parsing (Anthropic)

Flow after a candidate uploads a CV:

```text
Upload CV
  → ParseCandidateCvJob (background)
    → CvTextExtractor          # PDF / DOC / DOCX → plain text
    → CvStructuringService     # Anthropic Messages API → JSON profile fields
    → CandidateProfilePrefillService  # fill blank profile + nested records
  → Turbo Stream UI updates (processing / completed / failed)
```

### `CvStructuringService`

- Calls `https://api.anthropic.com/v1/messages` with the extracted CV text
- Instructs Claude to return **only JSON**, never invent missing values, and support Dutch + English
- Maps job function to the platform’s fixed categories
- **Without an API key**, uses a lightweight heuristic fallback (email / phone / known skills / language keywords) so local development still works

Set your key before relying on AI extraction:

```bash
export ANTHROPIC_API_KEY=sk-ant-...
# or put it in .env / credentials as above
```

### `ParseCandidateCvJob`

- Sets document status: `pending` → `processing` → `completed` or `failed`
- Broadcasts Turbo Stream updates to the upload panel
- On success, stores structured output on the document and prefills the candidate profile (without blocking on incomplete required fields)

### Prefill rules

- Only fills **blank** profile fields (does not overwrite candidate edits)
- Matches skills to the platform list; unknown skills become free-text suggestions for recruiters
- Creates languages, educations, and work experiences from the structured payload

## ViewComponents

The profile review form is built with ViewComponent (not large ERB partials):

```text
app/components/
  application_component.rb
  form_field_component.*                 # shared label + required asterisk
  onboarding/
    profile_form_component.*             # form shell + section orchestration
    profile_form/
      personal_details_component.*
      job_preferences_component.*
      languages_component.* + language_fields_component.*
      employment_component.*
      educations_component.* + education_fields_component.*
      work_experiences_component.* + work_experience_fields_component.*
      skills_component.*
      availability_component.*
      additional_information_component.*
      consent_and_submit_component.*
```

Rendered from onboarding show:

```erb
<%= render Onboarding::ProfileFormComponent.new(profile: @profile) %>
```

## Privacy & access

- CV files are **not** publicly linked; downloads go through `CandidateDocumentsController#download` and are streamed with `send_data`
- Allowed: owning candidate, admin, recruiter
- Blocked: guests and other candidates
- Public registration always creates `candidate` accounts (role cannot be escalated via params)

## Notifications

When a candidate completes their profile, `CandidateProfileMailer#submitted_notification` emails all staff (`User.staff`) with a link to the admin profile page.

## Tests

Run the suite:

```bash
bundle exec rspec
```

Coverage includes:

| Area | Specs |
|------|--------|
| Models | Profile validations, documents, skills / freetext, associations |
| Services | `CvTextExtractor`, `CvStructuringService` (fallback), `CandidateProfilePrefillService` |
| Jobs | `ParseCandidateCvJob` success and failure paths |
| Requests | Onboarding flow (upload, complete profile, `skill_ids`), registration, access control |
| Mailers | Staff notification recipients and admin link |
| Components | `FormFieldComponent` required-asterisk behaviour |

Active Job and Action Mailer use the `:test` adapters in the test environment so jobs and emails can be asserted with RSpec helpers.

## Useful commands

```bash
bin/dev                 # web + Tailwind watch
bin/rails db:seed       # skills, languages, staff users
bundle exec rspec       # full test suite
bin/jobs                # run Solid Queue workers (if used for background jobs)
```

## Deployment notes

- Ensure `ANTHROPIC_API_KEY` (or credentials) is set in production for AI parsing
- Run a job worker so `ParseCandidateCvJob` is processed
- Install `pdftotext` / LibreOffice on the host if you accept PDF / DOC uploads
