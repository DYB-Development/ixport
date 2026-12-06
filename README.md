# ixport

CSV import and export for Rails apps. An app registers the types of CSV a person can import and the fields each one maps to, and the CSV downloads a person can export.

## Installation

Add the gem and run its install generator, which copies the migrations for its tables:

```ruby
gem "ixport"
```

```bash
bundle install
bin/rails generate ixport:install
bin/rails db:migrate
```

After updating the gem, run its update generator to copy any migrations added since it was installed, then migrate:

```bash
bin/rails generate ixport:update
bin/rails db:migrate
```

Mount the engine at the path its pages should live under:

```ruby
mount Ixport::Engine => "/data_imports"
```

## Configuration

Every setting has a default that matches a Jumpstart app, so set only what differs in your app:

```ruby
Ixport.configure do |config|
  config.authentication_method = :authenticate_user! # runs before every ixport page
  config.current_person_method = :current_user       # returns the person who starts and views imports
  config.current_account_method = :current_account   # returns the account an import belongs to
  config.layout = "application"                      # the layout ixport's pages are drawn in
  config.inline_row_limit = 1_000                    # the most rows an import may have when it runs inside the request
  config.background_runner = nil                     # :wallflower, or the name of the app's own runner class
  config.base_controller = "::ApplicationController" # the controller ixport's pages inherit, with its checks and helpers
end
```

`config.base_controller` is read when ixport's controllers load, so set it in an initializer. Name a controller such as an admin area's base controller to give ixport's pages that area's access checks.

## Mapped imports and importers

A mapped import is a type of CSV a person can import into one of the app's records. Register each one in an initializer with its key, its title and the name of its importer class:

```ruby
Ixport.register_import :products, title: "Products", importer: "ProductImporter"
```

An app whose registered importer class does not exist fails to boot, with a message naming the class.

The engine's root page lists every registered import by its title, each linking to its upload page.

An importer lists the fields a person maps the file's columns to, each with the label the person sees. It names the field or fields rows are matched on, and the records a row may match, which it reaches through the `person` and `account` the import is for:

```ruby
class ProductImporter < Ixport::Importer
  field :sku, label: "SKU"
  field :price_cents, label: "Price"
  match_on :sku

  def records
    account.products
  end
end
```

Each field's key is the record's attribute name. ixport looks up every match value in the file with one query against `records`. A row whose match values equal one of those records on every match field updates it, and a row that matches nothing adds a new record built from `records`. Values are compared as the record's own types, so `12.50` in a file matches `12.5` stored on a record. A row with a blank value in any match field, or whose file has no column mapped to one, always adds a record.

To match on several fields, name them all, for example `match_on :happened_on, :amount, :name`.

## Importing into a chosen record

An import can add its rows to one record the app chooses, such as questions uploaded into one quiz. The app names that record in the link to the upload page, as its Global ID:

```erb
<%= link_to "Import questions", ixport.new_import_path(key: :quiz_questions, target: @quiz.to_global_id) %>
```

The import keeps that record through upload, mapping, preview and run, and its importer reaches it as `target`:

```ruby
class QuizQuestionImporter < Ixport::Importer
  field :prompt, label: "Question"
  match_on :prompt

  def records
    target.questions
  end
end
```

A link naming a record that does not exist answers not found. Anyone can edit the link, so the registration's `allow:` rule decides which records a person may import into, as described under [Who may import or export](#who-may-import-or-export). An import opened with no record has a `target` of `nil` and works as before. Run `bin/rails generate ixport:update` after updating, for the migration that lets an import keep its record.

## Refusing a whole file

An import can be registered to save nothing from a file in which any row is refused, so a partial import never leaves half of a quiz's questions added:

```ruby
Ixport.register_import(:quiz_questions, title: "Quiz questions", importer: "QuizQuestionImporter", refuse_whole_file: true)
```

While any row is refused, its preview offers no Run import button and says to fix the refused rows in the file and upload it again. A run of such a file, inside the request or in the background, saves no row, records each refused row and counts no row added or updated. When every row is valid, every row is saved. If the run stops on an error, every row it saved is undone and it counts no row added or updated. Imports registered without `refuse_whole_file` work as before.

## Uploading and mapping a file

From the engine's root page, a person picks a registered import and uploads a CSV for it. The upload is refused, with a message on the upload page, when the file is not UTF-8 text, when its quoting is broken (the message names the line where reading stopped), when it has no header row, or, in an app with no background runner, when it has more rows than `config.inline_row_limit`. A byte order mark at the start of the file is ignored, so the first column keeps its name.

After uploading, the person matches each column of the file's header row to one of the importer's fields, by its label, or skips it. Saving the mapping moves them on to the preview, and going back to the mapping page shows the choices already made.

The preview shows how many rows will add a record, update one or be refused, before anything is saved. It lists each row that will update a record and each refused row, by its row number in the file, with the reason the record gives for a refusal. A row is refused when the record it builds is not valid. Viewing the preview saves nothing, and the person can go back from it to change the mapping.

## Running an import

The person runs the import from the preview. With no background runner configured, it runs inside the request. Each row that passes the record's validations is saved, updating the record it matches or adding a new one. Each row that fails them is refused and kept with its row number and reason, and the record it matched is left unchanged.

The import's result page then shows its status, how many rows the file had, how many were added and how many updated, and lists each refused row. It shows the same thing on every later visit. A finished import offers no Run button, its preview leads to its result page, and running it again adds or changes nothing.

An import belongs to the person and account that uploaded it, and anyone else gets not found when they open it.

An import whose run raises an error stops there and is marked failed. Its page shows the error's message and how many rows were added and updated before it stopped, and those rows stay saved. The error is reported through `Rails.error`. Through wallflower, the task fails with the same message and still links to the import's page.

The engine's root page also shows the person's imports in the current account as a table, newest first, one row per import. Each row shows its source, file name, status and date, and its added, updated and refused counts once it has run. A sourced import's row shows how many records have been recorded against it as added. Each row's source opens the page for the step the import has reached: its mapping, its preview, or its result. On a phone the table reads as a list.

## Running imports in the background

With `config.background_runner` set, every import runs through the runner, whatever its size, and the inline row limit does not apply. Having wallflower loaded does not set it.

Set it to `:wallflower` to run imports as wallflower tasks. Running an import then starts a task and takes the person to the task page, which shows its progress, the rows it changed and refused, and a link to the import's result page when it finishes. The host must mount wallflower under its own name. Run `bin/rails generate ixport:update` after updating, for the migration that links an import to its task.

Set it to the name of the app's own runner class to run imports another way. ixport hands each import to the class's `enqueue`, and the runner later runs it with `Ixport.run_import`. Until then the import's page shows it as running:

```ruby
class ImportRunner
  def self.enqueue(import)
    RunImportJob.perform_later(import.id)
  end
end

class RunImportJob < ApplicationJob
  def perform(import_id)
    Ixport.run_import(Ixport::Import.find(import_id))
  end
end
```

## Fixed exports

A fixed export is a CSV download whose columns the app chooses. Register each one in an initializer with its key, its title and the name of its exporter class:

```ruby
Ixport.register_export :products, title: "Products", exporter: "ProductExporter"
```

An app whose registered exporter class does not exist fails to boot, with a message naming the class.

An exporter lists its columns, each with the label that heads it in the CSV. A column can come from a related record by naming the association it comes through. `records` returns the records to export, reached through the `person` and `account` the download is for:

```ruby
class ProductExporter < Ixport::Exporter
  column :sku, label: "SKU"
  column :price_cents, label: "Price"
  column :name, label: "Category", through: :category

  def records
    account.products.includes(:category)
  end
end
```

The engine's exports page, at `exports` under the mount path, lists every registered export by its title, each linking to its download. The download's header row is the exporter's column labels in order, followed by one row per record.

## Chosen exports and templates

An export registered with `chosen: true` lets a person pick its columns instead of taking all of them. It uses the same type of exporter:

```ruby
Ixport.register_export :products, title: "Products", exporter: "ProductExporter", chosen: true
```

On the exports page, a chosen export lists its saved templates and offers New template. A template has a name and the exporter's columns picked in order, and downloading it gives a CSV of only those columns. Every member of an account sees, downloads, edits and deletes the account's templates, and another account's templates answer not found. A template whose column the exporter no longer lists still downloads, without that column.

## Who may import or export

Any import or export registration can take an `allow:` rule. It receives the signed-in person and the current account, and returns true to allow them. A rule can call the app's own Pundit policy:

```ruby
Ixport.register_import :products, title: "Products", importer: "ProductImporter",
  allow: ->(person, account) { ProductImportPolicy.new(person, account).create? }
```

A rule that takes a third argument also receives the import's chosen record, or `nil` when there is none, and returns false to refuse it:

```ruby
Ixport.register_import :quiz_questions, title: "Quiz questions", importer: "QuizQuestionImporter",
  allow: ->(person, account, quiz) { quiz.nil? || quiz.account == account }
```

A link or upload naming a record the rule refuses answers not found, and so does every page of an import whose record it refuses. A rule that takes two arguments is called as before.

A person the rule refuses does not see that import or export listed, nor their past imports of it, and every one of its pages and downloads answers not found. A registration with no rule is open to every signed-in person.

## Imports from a source

Data an app brings in from somewhere other than an uploaded CSV file, such as another service's API, can still be recorded as an import. Register the source once:

```ruby
Ixport.register_source :github_move, title: "GitHub move",
  allow: ->(person, _account) { person.staff? }
```

Then open an import from it for a person and an account:

```ruby
import = Ixport.open_import(:github_move, person: current_user, account: current_account)
```

The import has no file, and it is running from the moment it opens. Opening an import from a source that is not registered raises `Ixport::UnknownSource`. The imports page lists sourced imports among the person's CSV imports, under the source's title, and each opens at its result page, which offers no mapping, preview or run. The `allow:` rule works as it does for an import registration.

Run `bin/rails generate ixport:update` on an app that installed an earlier ixport, for the migration that adds an import's source.

## Records an import created

A host records each record it created against an open import:

```ruby
import.record_created(plan)
```

Recording the same record against the same import twice keeps it once. The import's result page shows a table with one row per kind and how many records of that kind were recorded against it. Each kind opens a page listing the import's records of that kind as a table.

Register a kind for each record class to say how its records are shown:

```ruby
Ixport.register_kind Plan, label: "Plan",
  name: ->(plan) { plan.title },
  path: ->(plan) { Rails.application.routes.url_helpers.plan_path(plan) }
```

The result page names each kind by its label, and a kind's page shows each record's name, linked to its page. A record of a class with no kind registered is listed by its class name and id, unlinked. A record deleted since it was recorded is listed by its class name and id, marked deleted.

Run `bin/rails generate ixport:update` on an app that installed an earlier ixport, for the migration that adds the records an import created.

## Ending a sourced import

A host ends a sourced import once its work is done, as finished or as failed with a reason:

```ruby
import.finish!
import.fail!("GitHub refused the token")
```

The import's result page then shows Finished or Failed and when it ended, and a failed import's page shows the reason. Recording a record against an ended import, or ending it again, raises `Ixport::ImportEnded`. A new run opens a new import.

When the work stops partway and can be carried on later, such as at another service's rate limit, the host marks the import stopped with a reason instead:

```ruby
import.stop!("GitHub's rate limit was reached")
```

A stopped import is not ended. Its result page and its entry on the imports page show it as stopped and needing to be finished, with the reason and when it stopped, and it never shows as stalled. Recording a record against it shows it as running again, and the host can stop it again or end it as finished or failed. Stopping an ended import raises `Ixport::ImportEnded`.

A running sourced import shows as stalled once nothing has been recorded against it for an hour.

Run `bin/rails generate ixport:update` on an app that installed an earlier ixport, for the migration that adds when an import ended or stopped and why it stopped.

## Claude Code agents

ixport ships its own Claude Code agents through [the_local](https://github.com/DYB-Development/the_local). An app that lists ixport in its Gemfile and runs `bundle exec the_local install` gets them in `.claude/agents/`.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
