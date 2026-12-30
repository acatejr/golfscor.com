# Course Data Structure Report

## Summary

The five scorecard PDFs in `data/` contain rich golf-course information: contact details, multiple tees, per-hole yardages, pars, handicap indexes, and USGA-style rating/slope values. The PDFs are visually similar but not identical, so the storage schema should be normalized enough to support every course while still being simple to query.

Examples reviewed:

- `TCG-El-Rio-Scorecard.pdf`
- `TCG-Fred-Enke-Scorecard.pdf`
- `TCG-Randolph-Dell-Urich-Scorecard.pdf`
- `TCG-Randolph-North-Scorecard.pdf`
- `TCG-Silverbell-Scorecard.pdf`

## What the PDFs contain

Each scorecard includes:

1. **Course identity / contact**
   - Address, city, state, ZIP, phone, website
   - Example: `1400 West Speedway Blvd | Tucson, AZ 85745 | 520-791-4229`
2. **Tee options**
   - Base tees: `Blue`, `White`, `Red`, `Gold`, `Yellow`, `Silver`
   - Composite tees: `Blue/White`, `White/Gold`, `White/Red`, `Gold/Red`, `Yellow/Red`
   - Each tee has per-gender **course rating** and **slope rating**
3. **Hole-level data (18 holes)**
   - Hole number
   - Par
   - Yardage for each tee
   - Handicap index, often split by gender (`MEN’S HANDICAP` / `WOMEN’S HANDICAP` or color-specific rows)
   - Front-nine / back-nine / total yardage per tee
4. **Metadata**
   - Local rules text
   - Scorecard attestation / revision date
   - Composite tee total yardages listed separately at the bottom

## Parsing / quality notes

- **Course names are not always in the text.** Some PDFs start with the address and only say `GOLF COURSE`. Filenames are currently the best source of the real name, but a curated name field should be stored.
- **One PDF can hold two courses.** `TCG-Randolph-North-Scorecard.pdf` contains both *North* and *Dell Urich* rating tables, even though the filename only mentions North.
- **Composite tees are first-class rows.** They are listed alongside base tees with their own rating/slope, so they should be stored as distinct tee records rather than computed relationships.
- **Handicap rows vary.** Some scorecards label them by color (e.g., `RED/SILVER HANDICAP`), others by gender (`MEN’S HANDICAP` / `WOMEN’S HANDICAP`). Normalizing by gender keeps queries consistent.

## Proposed schema

### `courses`

Core information about a golf course.

| Field | Type | Notes |
|-------|------|-------|
| `id` | `bigint` / UUID | Primary key |
| `name` | `string` | Canonical name, e.g. `"El Rio Golf Course"` |
| `slug` | `string` | URL-safe identifier, e.g. `"el-rio"` |
| `address` | `string` | Street address |
| `city` | `string` | |
| `state` | `string` | e.g. `AZ` |
| `postal_code` | `string` | |
| `country` | `string` | Default `"US"` |
| `phone` | `string` | |
| `website_url` | `string` | |
| `local_rules` | `text` | Full local rules text |
| `operator` | `string` | e.g. `"Tucson City Golf"` |
| ` inserted_at` / `updated_at` | `utc_datetime` | |

### `tees`

A tee option for a course. Composite tees like `Blue/White` are stored as their own row.

| Field | Type | Notes |
|-------|------|-------|
| `id` | `bigint` / UUID | Primary key |
| `course_id` | `references courses` | |
| `name` | `string` | e.g. `"Blue"`, `"White/Gold"` |
| `color` | `string` | Base color for UI sorting; for composites, pick the first or a distinct value |
| `sort_order` | `integer` | Longest-to-shortest order for display |
| `front_nine_yardage` | `integer` | Optional cache, or computed from holes |
| `back_nine_yardage` | `integer` | Optional cache, or computed from holes |
| `total_yardage` | `integer` | Optional cache, or computed from holes |
| `inserted_at` / `updated_at` | `utc_datetime` | |

### `tee_ratings`

USGA course rating and slope, split by gender because the same physical tee has different values for men and women.

| Field | Type | Notes |
|-------|------|-------|
| `id` | `bigint` / UUID | Primary key |
| `tee_id` | `references tees` | |
| `gender` | `string` | `"men"` or `"women"` |
| `course_rating` | `float` | e.g. `70.3` |
| `slope_rating` | `integer` | e.g. `124` |
| `effective_date` | `date` | Scorecard attestation / revision date if known |

### `holes`

Per-hole static data. Yardage lives in a separate table so the same hole can support many tees without wide nullable columns.

| Field | Type | Notes |
|-------|------|-------|
| `id` | `bigint` / UUID | Primary key |
| `course_id` | `references courses` | |
| `number` | `integer` | 1–18 |
| `par` | `integer` | |
| `handicap_men` | `integer` | Stroke index for men |
| `handicap_women` | `integer` | Stroke index for women |
| `inserted_at` / `updated_at` | `utc_datetime` | |

### `hole_yardages`

Yardage from a given tee to a given hole.

| Field | Type | Notes |
|-------|------|-------|
| `id` | `bigint` / UUID | Primary key |
| `hole_id` | `references holes` | |
| `tee_id` | `references tees` | |
| `yardage` | `integer` | |

A uniqueness constraint on `[:hole_id, :tee_id]` prevents duplicate yardages.

### `scorecard_revisions` (optional)

If you want to keep history of where the data came from and when it changed.

| Field | Type | Notes |
|-------|------|-------|
| `id` | `bigint` / UUID | Primary key |
| `course_id` | `references courses` | |
| `source_url` | `string` | e.g. PDF filename or URL |
| `effective_date` | `date` | Date printed on the scorecard |
| `notes` | `text` | Any parsing notes |

## Example El Rio mapping

| PDF Concept | Storage |
|-------------|---------|
| Name inferred from filename | `courses.name = "El Rio Golf Course"`, `slug = "el-rio"` |
| `1400 West Speedway Blvd \| Tucson, AZ 85745` | `address`, `city`, `state`, `postal_code` |
| `Blue` tee: `69.4 / 124` for men | `tees.name = "Blue"` + `tee_ratings{gender: "men", course_rating: 69.4, slope_rating: 124}` |
| `White` tee: `67.4 / 119` men, `73.1 / 123` women | One `tees` row with two `tee_ratings` rows |
| Hole 1: par 4, men’s hdcap 13 | `holes{number: 1, par: 4, handicap_men: 13}` |
| Hole 1 Blue yardage 353 | `hole_yardages{hole_id: 1, tee_id: blue, yardage: 353}` |
| `BLUE/WHITE 6142` composite total | A separate `tees` row named `"Blue/White"` with cached `total_yardage: 6142` and its own `tee_ratings` if provided |

## Suggested migration

```elixir
defmodule Golfscor.Repo.Migrations.CreateCoursesAndTees do
  use Ecto.Migration

  def change do
    create table(:courses) do
      add :name, :string, null: false
      add :slug, :string, null: false
      add :address, :string
      add :city, :string
      add :state, :string
      add :postal_code, :string
      add :country, :string, default: "US"
      add :phone, :string
      add :website_url, :string
      add :local_rules, :text
      add :operator, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:courses, [:slug])

    create table(:tees) do
      add :course_id, references(:courses, on_delete: :delete_all), null: false
      add :name, :string, null: false
      add :color, :string
      add :sort_order, :integer
      add :front_nine_yardage, :integer
      add :back_nine_yardage, :integer
      add :total_yardage, :integer

      timestamps(type: :utc_datetime)
    end

    create table(:tee_ratings) do
      add :tee_id, references(:tees, on_delete: :delete_all), null: false
      add :gender, :string, null: false
      add :course_rating, :float
      add :slope_rating, :integer
      add :effective_date, :date

      timestamps(type: :utc_datetime)
    end

    create unique_index(:tee_ratings, [:tee_id, :gender])

    create table(:holes) do
      add :course_id, references(:courses, on_delete: :delete_all), null: false
      add :number, :integer, null: false
      add :par, :integer, null: false
      add :handicap_men, :integer
      add :handicap_women, :integer

      timestamps(type: :utc_datetime)
    end

    create unique_index(:holes, [:course_id, :number])

    create table(:hole_yardages) do
      add :hole_id, references(:holes, on_delete: :delete_all), null: false
      add :tee_id, references(:tees, on_delete: :delete_all), null: false
      add :yardage, :integer, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:hole_yardages, [:hole_id, :tee_id])
  end
end
```

## Recommendations

1. **Store composite tees explicitly.** Do not try to derive `Blue/White` from `Blue` and `White` holes; the PDF treats them as independent tees with their own totals and ratings.
2. **Normalize tee ratings by gender.** That lets the same schema handle scorecards that label the rows as gender-based or color-based.
3. **Compute totals from `hole_yardages`**, but cache them on `tees` if you render scorecards frequently.
4. **Keep a raw `local_rules` text field.** The rules differ per course and are not structured enough to model atomically.
5. **Add a manual course-name mapping step during import.** Because the PDFs do not consistently spell out the course name, seeding should map filenames/headers to canonical `name` and `slug` values.
