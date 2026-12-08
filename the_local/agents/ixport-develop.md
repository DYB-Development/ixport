---
name: ixport-develop
description: Use PROACTIVELY for setting up CSV imports and exports in a Rails app that has ixport — registering a mapped import, writing its importer class, declaring the fields a person maps a CSV's columns to, choosing the field or fields rows are matched on, scoping the records an import may add or update to the signed-in person or account, limiting which people may use an import or export with an access rule such as the app's own Pundit policy, linking to an import's upload page, explaining the upload, column-matching, preview and result pages and their messages, explaining the table of a person's past imports on the imports page, explaining what running an import saves and refuses, explaining what a person sees when an import fails partway and which rows it keeps, running imports in a background job through the app's own runner class, explaining what a person sees while an import runs in the background, registering a fixed export or a chosen export, writing its exporter class, declaring its columns including columns taken from a related record, computing a column's value, scoping the records an export may hold, letting an account save named templates of picked columns for an export, explaining the new, edit and delete template pages and what a template's download holds, linking to the exports page, one export's CSV download or one template's download, making the app's own import job fail with Ixport::ImportFailed, registering a source for data the app brings in from somewhere other than an uploaded file, opening an import from a source with Ixport.open_import, ending a sourced import with finish! or fail! or marking it stopped with stop!, marking an import undone with undo! once the app's own code has removed what it brought in, checking whether an import was undone with undone?, handling Ixport::ImportEnded, explaining what a person sees for a sourced import that is running, stalled, stopped, finished, failed or undone, handling Ixport::UnknownSource, recording the records the app's own code created against an import with record_created, registering a kind with Ixport.register_kind so those records show a label, a name and a link, explaining the table of created records on an import's result page and the page listing an import's records of one class, linking to an upload page that imports into one chosen record such as a quiz, writing an access rule that checks that chosen record, registering an import that saves nothing from a file with any refused row, and fixing a boot that fails with Ixport::MissingImporter or Ixport::MissingExporter — MUST BE USED instead of hand-writing a CSV upload controller, a column-mapping form, a row-matching loop, an import preview, a loop that saves imported rows, a background job that saves imported rows, a rescue that records why an import stopped, a permission check in front of an import or export page, a CSV download action, a loop that writes records to a CSV, or a model and form for saved column picks, a table of records an import made, or a page listing them.
tools: Bash, Read, Write, Edit, Grep
scope: CSV import and export — a mounted engine where a signed-in person sees the mapped imports and the exports the host app registers, each import backed by an importer class and each export by an exporter class the host writes, where an export is either fixed or chosen, and a chosen export lets the account save named templates of picked columns
---

This local adds mapped imports, fixed exports, chosen exports and sources to a Rails app that already has ixport installed by following the steps below exactly. It writes one importer or exporter class and one registration line per import or export, one registration line per source, and it invents no method, option, route or file that is not listed here.

## What ixport is

ixport is a Rails engine that lets a signed-in person import a host app's records from CSV files and download them as CSV files. The app registers each type of CSV a person can import, called a mapped import, and writes an importer class that names the fields the CSV's columns map to, the field or fields rows are matched on, and the records a row may add to or update. A person picks an import, uploads a CSV file for it, matches each of the file's columns to one of the importer's fields, sees a preview of how many rows will add a record, update one or be refused, runs the import to save those rows, and then sees how many rows were added and updated and each refused row. When the run stops on an error, the import is marked failed, keeps the rows it saved before stopping, and its page shows the error. An import runs within the request by default, or, when the app is set up for it, in the background through wallflower or through a runner class the app writes. The imports page also shows the person's own past imports in the current account as a table, each opening at the step it has reached. The app also registers each CSV a person can download, and writes an exporter class that names the columns the file can hold, in order, and the records it holds one row each for. An export is either fixed or chosen. A fixed export always holds every declared column, and a person downloads it from the exports page. A chosen export lets people in the current account save named templates, each a picked list of the exporter's columns in a picked order, and a person downloads a template from the exports page to get a file holding only those columns. Data the app brings in from somewhere other than an uploaded file, such as another service's API, can be recorded as an import too: the app registers a source, and its own code opens an import from that source for a person and an account, which is listed among that person's past imports and has a result page but no file, mapping, preview or run. The app's code ends that import as finished or failed once its work is done, or marks it stopped with a reason when the work stops partway, and its result page and its entry under past imports show which. Once the app's own code has removed the records an import brought in, it can mark the import undone, which clears the import's list of created records and ends it. The app's own code can record each record it created against any import. The import's result page then shows a table with one row per class of those records, each with the label the app registered for the class and how many were created, and each row links to a page listing the import's records of that class by the name and link the app registered for it. An import can also be opened for one record the app chooses, such as a quiz its questions are added to, and an import can be registered to save no row from a file in which any row is refused. Fire this local when a developer wants an import's result page to show the records their own code created for it, wants those records shown with a label, a name and a link, wants a CSV import to add its rows to one chosen record, wants an import that saves nothing unless every row is valid, or when a developer wants to record data brought in from another service as an import, or wants to mark such an import finished, failed, stopped or undone, or when a developer wants people to load one of the app's records from a spreadsheet or download them as one, wants people to pick which columns an export holds, wants to link to an import's upload page, the exports page, an export's download or a template's download, asks what the upload, column-matching, preview, result, exports or template pages do, asks what the list of past imports shows, asks what running an import saves, what happens when a run fails, or what an export's or template's file holds, wants imports run in a background job of the app's own, or when the app fails to boot with `Ixport::MissingImporter` or `Ixport::MissingExporter`.

## Interface

- `Ixport.register_import` — `Ixport.register_import(key, title:, importer:, allow: nil, refuse_whole_file: false)` registers one mapped import under a key, with the title a person sees, the name of its importer class, optionally an access rule that decides which people may use it and, when it takes a third argument, which chosen records they may import into, and optionally `refuse_whole_file: true` so a run saves no row from a file in which any row is refused.
- `Ixport.register_source` — `Ixport.register_source(key, title:, allow: nil)` registers one source under a key, with the title a person sees for its imports, and optionally an access rule that decides which people may see them.
- `Ixport.open_import` — `Ixport.open_import(source, person:, account:)` saves and returns a new import from the source registered under the key `source`, belonging to `person` and `account`, with no file and the status running.
- `Ixport.register_kind` — `Ixport.register_kind(record_class, label:, name:, path:)` registers how records of one class are shown among an import's created records: the label naming their row in the result page's "Created" table and titling their records page, a lambda taking the record and returning its name, and a lambda taking the record and returning the path its name links to.
- `Ixport::Import#record_created` — `import.record_created(record)` records one saved record the app's own code created against the import, keeping it once however many times it is recorded, so the import's result page lists it. It sets a stopped import back to running, otherwise updates the time the import last changed, and raises `Ixport::ImportEnded` when the import has finished, failed or been undone.
- `Ixport::Import#finish!` — `import.finish!` ends the import as finished and records the time it ended, and raises `Ixport::ImportEnded` when the import has already finished, failed or been undone.
- `Ixport::Import#fail!` — `import.fail!(reason)` ends the import as failed with `reason` as its error message and records the time it ended, and raises `Ixport::ImportEnded` when the import has already finished, failed or been undone.
- `Ixport::Import#stop!` — `import.stop!(reason)` marks the import stopped with `reason` as its stop reason and records the time it stopped, leaving it not ended so it can be recorded against, stopped again or ended later, and raises `Ixport::ImportEnded` when the import has already finished, failed or been undone.
- `Ixport::Import#undo!` — `import.undo!` removes every record recorded against the import with `record_created` from the import's list, without deleting the records themselves, and ends the import as undone with the time it ended, whatever its status was.
- `Ixport::Import#undone?` — `import.undone?` returns true once `undo!` has marked the import undone, and false otherwise.
- `Ixport::ImportEnded` — the error `record_created`, `finish!`, `fail!` and `stop!` raise on an import that has finished, failed or been undone, with the message "This import has ended, so no more records can be recorded against it.", "This import has ended, so it cannot be ended again." or "This import has ended, so it cannot be stopped."
- `Ixport::UnknownSource` — the error `Ixport.open_import` raises when no source is registered under the key it was given, with the message "Ixport has no source registered as <key>."
- `Ixport::Importer` — the base class every importer inherits from.
- `field` — `field key, label:` is called in an importer's class body and declares one field a CSV column can be mapped to, with the label a person sees.
- `match_on` — `match_on key` or `match_on key, key, ...` is called in an importer's class body and names the declared field or fields a row is matched to an existing record on, where a row matches a record only when it equals the record on every one of them.
- `records` — an instance method every importer and every exporter defines: in an importer it returns the Active Record relation a row may update a record from and adds a new record to, and in an exporter it returns the records the CSV holds, one row each, in the order returned.
- `person` — returns the signed-in person, for use inside `records` and `value`: in an importer the person who uploaded the file, in an exporter the person downloading it.
- `account` — returns the current account, for use inside `records` and `value`: in an importer the account current when the file was uploaded, in an exporter the account current when the file is downloaded, and `nil` when the app has no current account.
- `Ixport::MissingImporter` — the error raised when the app boots if a registered import names an importer class that does not exist.
- `Ixport::MissingExporter` — the error raised when the app boots if a registered export names an exporter class that does not exist.
- `Ixport::ImportFailed` — the error a background run is failed with when its import stopped on an error, carrying the import's error message: wallflower's task raises it, and the app's own job may raise it.
- `Ixport.run_import` — `Ixport.run_import(import)` or `Ixport.run_import(import, reporter: reporter)` runs one import that a runner was handed, as the signed-in person and in the account it was uploaded with, saving and refusing its rows the same way as a run within the request, marking the import failed rather than raising when the run stops on an error, and optionally reporting each row to `reporter`.
- `enqueue` — `enqueue(import)` is the class method the app's own runner class defines, which ixport calls with each import a person runs, once the import is marked running, so the runner can arrange for `Ixport.run_import` to run it later.
- `GET /` — the engine's root page, at the path the engine is mounted under, which lists every registered import by its title, each linking to that import's upload page, and then shows the signed-in person's past imports in the current account, sourced imports among them, newest first, as a table with the columns "Source", "File", "Status", "Made", "Added", "Updated" and "Refused", each import's title linking to the step it has reached.
- `GET /imports/new` — the upload page for one import, given the import's registered key as the `key` query parameter and optionally a chosen record's Global ID as the `target` query parameter, which shows the import's title, the labels of the fields the import expects, a CSV file field and an Upload button.
- `POST /imports` — takes the `key`, `file` and optional `target` parameters, stores the uploaded file as an import belonging to the signed-in person and the current account, and to the chosen record when one is named, and redirects to that import's column-matching page.
- `GET /imports/:import_id/mapping` — the column-matching page, titled "Match columns", which lists each column header from the file's first row beside a select of the importer's field labels and a "Skip" choice, and which gets a not found response for a sourced import.
- `PATCH /imports/:import_id/mapping` — saves which field each column maps to and redirects to the import's preview page, and gets a not found response for a sourced import.
- `GET /imports/:import_id/preview` — the preview page, titled "Preview", which shows how many rows will add a record, update one or be refused, lists each updating row and each refused row by its row number, saves nothing, and offers a "Run import" button, and which redirects to the import's result page once the import has finished or failed, or while it is running in the background, and which gets a not found response for a sourced import.
- `POST /imports/:import_id/run` — with no background runner, saves every row that adds or updates a record, records every refused row with its reason, marks the import finished, or failed when the run stops on an error, and redirects to the import's result page, and does nothing but redirect when the import has already finished or failed; with a background runner, marks a pending import running, hands it to the runner, and redirects to the wallflower task's page or, for the app's own runner, to the import's result page, marks the import pending again and redirects to its preview page with the message "This import did not start. Run it again." when the runner raises, and hands nothing to the runner and redirects to the import's result page when the import is already running, finished or failed; for a sourced import it gets a not found response and runs nothing.
- `GET /imports/:id` — the result page, titled "Import finished", which shows how many rows the run added and updated, how many data rows the file has unless the import is sourced, and lists each refused row by its row number with its reason, titled "Import running" with the message "This import is running." while a background run or a sourced import is under way, titled "Import stalled" with the message "This import has stopped making progress." once a running import has not changed for an hour, titled "Import failed" with the error the run stopped on, or the reason given to `fail!`, and the counts of rows saved before it stopped when the import failed, titled "Import stopped" with the warning "This import stopped partway and needs to be finished." and the stop reason and the time it stopped once `stop!` has stopped it, titled "Import undone" with the status "Undone" once `undo!` has undone it, which shows an "Ended" time for an import ended with `finish!`, `fail!` or `undo!`, which in every one of those states shows a "Created" table of the records recorded against the import with `record_created`, one row per record class with the kind's label, or the class name when no kind is registered, and the number of records, each row linking to that class's records page, and which redirects to the import's preview page when the import is pending.
- `GET /imports/:import_id/records/:id` — the records page of one import for one record class, given the class name as `:id`, titled with the kind's label or the class name, with a back link to the import's result page, which shows the import's records of that class recorded with `record_created` as a table with one "Name" column, in the order they were recorded, each name linked to the path its kind returns, and which gets a not found response for anyone who could not open the import's result page.
- `Ixport.register_export` — `Ixport.register_export(key, title:, exporter:, chosen: false, allow: nil)` registers one export under a key, with the title a person sees and the name of its exporter class, as a fixed export by default or as a chosen export when `chosen: true`, and optionally an access rule that decides which people may use it.
- `Ixport::Exporter` — the base class every exporter inherits from.
- `column` — `column key, label:, through: nil` is called in an exporter's class body and declares one column of the CSV, with the header a person sees, read from the record's `key` attribute, or from the `key` attribute of the related record named by `through:`.
- `value` — `value(record, column)` is the instance method that returns one cell of the CSV for one record and one declared column, and an exporter may override it to compute a cell.
- `GET /exports` — the exports page, titled "Exports", which lists every registered export by its title: a fixed export links to its download, and a chosen export lists the current account's templates for it with a "New template" button.
- `GET /exports/:id` — downloads the CSV of the export registered under the key given as `:id`, holding every declared column, as a file named after that key.
- `GET /exports/:export_id/templates/new` — the new template page for the chosen export registered under the key given as `:export_id`, which shows a "Template name" field and one column select per declared column.
- `POST /exports/:export_id/templates` — takes the `name` and `columns[]` parameters, saves a template for that chosen export belonging to the signed-in person and the current account, and redirects to the exports page.
- `GET /export_templates/:id` — downloads the CSV of one template, holding only its picked columns in its picked order, as a file named after the template's name.
- `GET /export_templates/:id/edit` — the edit template page, which shows the template's name and picked columns in the same fields as the new template page, and a Delete action.
- `PATCH /export_templates/:id` — takes the `name` and `columns[]` parameters, replaces the template's name and picked columns, and redirects to the exports page.
- `DELETE /export_templates/:id` — deletes the template and redirects to the exports page.

## How to use it

Steps 1 to 24 add a mapped import, and steps 19 to 23 of those cover running imports in the background. Steps 25 to 37 add an export, fixed or chosen. Steps 38 to 44 cover the templates of a chosen export. Steps 45 to 50 add a source, open imports from it, and end or stop them. Steps 51 to 55 record the records an import created and register how they are shown. Steps 56 to 58 open a mapped import for one chosen record. Steps 59 to 61 register a mapped import that refuses a whole file. Steps 62 to 65 mark an import undone. Do step 1 first in every case.

1. Check that ixport is installed: `bin/rails routes` lists a path served by ixport. If it does not, stop and hand the setup to the `ixport-install` local before going on. In every case, also check that `db/migrate/` has an `add_target_to_ixport_imports` migration and an `add_source_to_ixport_imports` migration and that both have run, because the engine's root page reads the `source` column of `ixport_imports`, every upload writes its `target` columns, and opening an import from a source saves an import with a `source` and no `key`, which only the `add_source_to_ixport_imports` migration allows. If either is missing, hand the update to the `ixport-install` local before going on. In every case, also check that `db/migrate/` has a `create_ixport_created_records` migration and that it has run, because the engine's root page and every import's result page read the table it adds, and without it those pages raise an error. If it does not, hand the update to the `ixport-install` local before going on. In every case, also check that `db/migrate/` has an `add_ending_to_ixport_imports` migration and that it has run, because the result page of every finished or failed import reads the `ended_at` column it adds, and `finish!`, `fail!`, `stop!` and `undo!` write the `ended_at`, `stopped_at` and `stop_reason` columns it adds. If it does not, hand the update to the `ixport-install` local before going on. For any import, also check that `db/migrate/` has an `add_error_message_to_ixport_imports` migration and that it has run, because a run that stops on an error writes the column it adds, and without it the run raises an error naming the missing column. If it does not, hand the update to the `ixport-install` local before going on. To run imports in the background, also check that `db/migrate/` has an `add_wallflower_task_to_ixport_imports` migration and that it has run, because pressing "Run import" with any background runner reads the column it adds, including with the app's own runner. If it does not, hand the update to the `ixport-install` local before going on. For a chosen export, also check that `db/migrate/` has a `create_ixport_export_templates` migration and that it has run. If it does not, hand the update to the `ixport-install` local before going on.

### A mapped import

2. Ask the developer which of the app's records the import loads, such as products or customers. Do not pick one.
3. Ask the developer which attributes of that record a person may import, and the label a person should see for each, such as "SKU" for `sku` or "Price" for `price_cents`. Do not decide which attributes are importable.
4. Ask the developer which of those fields, alone or together, identify an existing record, such as the SKU, or a transaction's date, amount and name. Do not pick the match fields.
5. Ask the developer which records a person may add to or update, such as the current account's products or the signed-in person's contacts. Do not pick the scope. An import that reaches every row of the table lets one account's file update another account's records.
6. Write the importer class in `app/importers/`, named after the record, inheriting from `Ixport::Importer`:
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
   - Call `field` once per attribute from step 3, in the order a person should see them. The key is the record's attribute name as a symbol, and `label:` is required.
   - Each field key must be an attribute the record can be assigned, because a row's mapped values are assigned to the record by those keys.
   - The labels are the choices on the column-matching page, in the order the fields are declared.
   - Call `match_on` once, with the key of every match field from step 4, each one a field declared with `field`, such as `match_on :sku` or `match_on :happened_on, :amount, :name`.
   - Each match field must be a column of the record's table, because the match is looked up with a database query.
   - Define `records` to return a relation of the record from step 5, built from `person` or `account`. A new record is built from this relation, so a record added through `account.products` already belongs to that account.
   - `account` is `nil` when the app has no current account, so a `records` that calls a method on `account` fails in that case. Ask the developer whether that can happen in this app.
   - Never define `initialize` in an importer. ixport builds the importer with the import's person and account.
7. Ask the developer what key and title the import gets. The key is a short symbol that identifies the import, such as `:products`. The title is what a person sees on the imports page and as the heading of the upload page, such as "Products".
8. Add the registration to the end of `config/initializers/ixport.rb`, and create the file if it does not exist:
   ```ruby
   Ixport.register_import :products, title: "Products", importer: "ProductImporter"
   ```
   Pass `importer:` the class name as a string, never the class itself, so the initializer does not load the class before the app's code is ready.

   Ask the developer whether every signed-in person may use this import, or only some. Do not decide who may. When only some may, pass `allow:` a rule that takes the signed-in person and the current account and returns true for a person who may use it, such as a call to the app's own Pundit policy:
   ```ruby
   Ixport.register_import :products, title: "Products", importer: "ProductImporter",
     allow: ->(person, account) { ProductImportPolicy.new(person, account).create? }
   ```
   - A registration with no `allow:` is open to every signed-in person.
   - The rule is called on every request to the import's pages and on every visit to the engine's root page, so it must not change anything.
   - `account` is `nil` when the app has no current account, so the rule must handle that when it can happen.
   - A person the rule refuses does not see the import on the engine's root page, does not see their own past imports of it under "Your imports", and gets a not found response from its upload, column-matching, preview, run, result and records pages, including for imports they uploaded before the rule refused them.
   - The rule is checked within the person's request only. A background run already handed to a runner still runs to the end.
   - A rule written with two arguments is called with the person and the account. A rule written with three is also called with the import's chosen record, as step 58 describes.
9. Start the app. If it fails to boot with `Ixport::MissingImporter`, the message names the import key and the class name that does not exist. Fix the class name in the registration, or the class name or file name of the importer, so the two match.
10. Visit the path the engine is mounted under while signed in. The page shows the heading "Imports" and lists each registered import the signed-in person is allowed to use by its title, in the order the imports were registered. With no import registered, or none the person is allowed to use, it shows "No imports are set up yet." Below that, once the signed-in person has uploaded any file or had any import opened for them, a "Your imports" section shows their past imports as a table:
    - It lists only imports belonging to the signed-in person in the current account, newest first, of imports and sources that are still registered and that the person is allowed to use. Imports by other people, or by the same person in another account, are not listed.
    - The table has the columns "Source", "File", "Status", "Made", "Added", "Updated" and "Refused", one row per import.
    - "Source" holds the import's title, or the source's title for a sourced import. "File" holds the uploaded file's name, and is empty for a sourced import. "Status" holds "Pending", "Running", "Stopped", "Finished", "Failed" or "Undone". "Made" holds the date the import was uploaded or opened, such as "Oct 10, 2026".
    - A stopped import's status also shows a "Needs to be finished" badge, and its row shows a "Reason" value holding its stop reason and a "Stopped" value holding the time it stopped, such as "Oct 10, 2026 3:05 PM".
    - An uploaded import that has finished fills "Added", "Updated" and "Refused" with its counts. A pending, running, stopped or failed uploaded import leaves all three empty.
    - A sourced import fills "Added" with the number of records recorded against it with `record_created`, whatever its status, and leaves "Updated" and "Refused" empty.
    - Each title links to the step the import has reached: the "Import finished" page once it has run, the "Preview" page once its mapping is saved with at least one column mapped, and otherwise the "Match columns" page. A running import's link leads to its "Import running" page, and a failed import's link leads to its "Import failed" page.
    - When the person has no past import, the section is not shown.
11. When the developer wants a link to one import's upload page from the app's own pages, ask where the link goes. Build its URL with the engine's route helper and the import's registered key:
    ```erb
    <%= link_to "Import products", ixport.new_import_path(key: :products) %>
    ```
    The key must be one that is registered. An unregistered key, or one whose rule refuses the person, gets a not found response. When the import has an `allow:` rule, show the link only to people the same rule allows.
12. The upload page lists the label of every field the importer declares under "Fields this import expects", in declared order. A person chooses a CSV file and presses Upload. The upload is refused, and the upload page is shown again with status 422 and one of these messages, when:
    - the file is not UTF-8 text: "This file is not UTF-8 text. Save it as UTF-8 and upload it again."
    - the file is not valid CSV, such as a quote left open: "This file could not be read past line N. Check the quotes on that line."
    - the file has no header row: "This file has no header row."
    - the file has more data rows than the inline row limit, not counting the header row: "This file has N rows, and the most an import can have is L." The limit is set by `ixport-install`, and it applies only when imports run within the request. With a background runner, a file of any length is accepted.
13. After an upload is accepted, the person is on the "Match columns" page. Each column header from the file's first row is listed with a select of the importer's field labels. "Skip" leaves that column unmapped. Pressing "Save mapping" saves the choices and takes the person to the "Preview" page.
14. The preview decides each data row's outcome this way:
    - The rows' values for the match fields are looked up in `records`, with one query for the whole file.
    - Each match value from the file is first converted to the type of the record's attribute, so "12.50" matches a decimal 12.5, "100.0" matches an integer 100, and "2026-10-10" matches that date. A text attribute still matches only the same text, with its case and spaces as written.
    - A row matches a record only when its converted values equal the record's on every match field.
    - A row that matches a record will update it with the row's mapped values. When several records equal the row on every match field, it updates only one of them, so tell the developer the match fields must identify one record.
    - A row that matches nothing, a row with a blank value in any match field, and every row of a file with no column mapped to one of the match fields will add a new record built from `records`.
    - A value of false for a true-or-false match field counts as blank, so that row adds a record.
    - A row whose added or updated record is not valid will be refused, with the record's own validation messages as the reason.
15. The preview page shows three counts, "Will add", "Will update" and "Will be refused". Under them it lists each row that will update a record under "Will update", and each refused row with its reason under "Will be refused", each by its row number in the file, where the header row is row 1. The refusal reasons are the record's validation messages, so tell the developer that the record's validations decide which rows are refused and what a person reads.
16. Viewing the preview adds and changes no record. Its back link returns the person to the "Match columns" page to change the mapping.
17. When the app has no background runner, pressing "Run import" on the preview page runs the import within the same request, with no background job. Steps 19 to 23 cover an app with a background runner, where rows are saved and refused by the same rules. The run:
    - Every row's outcome is decided again by the rules in step 14, against the records as they are at that moment, so the result can differ from the preview when records changed in between.
    - Every row that adds or updates a record is saved with `save!`, so the record's callbacks run as for any other save.
    - Every refused row is recorded with its row number and reason, and no record is saved for it.
    - Rows are saved in file order, and each row's save is undone on its own when it raises.
    - When anything raises during the run, such as a save hitting a database constraint the record's validations do not cover, the run stops at that row. The rows saved and refused before it stay saved, the rows after it are neither saved nor refused, and the import is marked failed with the error's message and the counts of rows added and updated before it stopped.
    - The error is reported through Rails' error reporter, so it reaches whatever error service the app has subscribed there. It is not raised to the person's request.
    - Tell the developer to cover every database constraint on the record with a validation, so a bad row is refused rather than stopping the run.
    - An import runs once. A second run request for the same import, including one sent at the same time as the first, adds and changes nothing and redirects to the result page. A failed import is not run again, so the rows after the one it stopped on can only be loaded by uploading them as a new import.
18. After the run, the person is on the result page:
    - When the run finished, the page is titled "Import finished". It shows three counts, "Added", "Updated" and "Rows in file", the number of data rows in the uploaded file, and, when any row was refused, lists each refused row under "Refused" by its row number with its reason.
    - When the run failed, the page is titled "Import failed". It shows the error's message, the line "Rows saved before it stopped stay saved.", the "Added" and "Updated" counts of rows saved before it stopped, and each row refused before it stopped.
    - The error's message is the exception's own message, such as a database's constraint error, so tell the developer that a person reads it as written.
    - Returning to this page later shows the same page. Visiting it for an import that has neither run nor started running redirects to its preview page. Once an import has finished or failed, its preview page redirects to this page, so it offers no "Run import" button.

### Running imports in the background

Whether imports run within the request, through wallflower, or through the app's own runner class is set by `ixport-install`. Steps 19 to 23 apply only when one of the two background runners is set.

19. With a background runner, pressing "Run import" marks the import running and hands it to the runner, and saves no row within the request:
    - With wallflower, the person is taken to the wallflower task's page, which shows the run's progress, the rows it changed and refused, and a link to the import's result page once the run ends. When the run failed, the task fails with `Ixport::ImportFailed` carrying the import's error message, and still links to the import's "Import failed" page.
    - With the app's own runner, the person is taken to the import's result page, titled "Import running", with the message "This import is running." and no counts. Once the run ends, the same page is titled "Import finished" or "Import failed" and shows what step 18 describes.
    - While the import runs, its preview page redirects to its "Import running" page, so it offers no "Run import" button, and the imports page lists it as "Running" with a link that leads to that page.
    - An import is handed to the runner once. A second run request for an import that is already running, finished or failed, such as one sent from a preview page left open, hands nothing to the runner and redirects to the import's result page.
20. For the app's own runner, ask the developer which background job system the app uses and which queue an import's job goes on. Do not pick either.
21. Write the runner class under the class name `ixport-install` set, with a class method `enqueue` that takes the import and starts a job, and write the job so it calls `Ixport.run_import` with the import:
    ```ruby
    class ImportRunner
      def self.enqueue(import)
        RunImportJob.perform_later(import)
      end
    end
    ```
    ```ruby
    class RunImportJob < ApplicationJob
      def perform(import)
        Ixport.run_import(import)
      end
    end
    ```
    - Pass the import itself to the job, as above, never its id, because the job gets the import back only from what it was passed.
    - `enqueue` is called within the person's request, so it must start the job and return, never run the import itself.
    - The value `enqueue` returns is not used.
22. `Ixport.run_import` runs the import by the rules in steps 14 and 17:
    - It builds the importer with the person who uploaded the file and the account current at that upload, so the job needs no signed-in person and `records` is scoped as it was for the preview.
    - It adds and changes nothing when the import has already finished or failed.
    - When the run stops on an error, it keeps the rows saved before it, marks the import failed, reports the error through Rails' error reporter, and returns without raising, as in step 17. The job therefore succeeds, and a retry of it would change nothing.
    - Ask the developer whether a failed import should also fail the job, such as to show it in the job system's failed list. If it should, raise `Ixport::ImportFailed` with the import's error message after the run, and turn off retries for it, since a retry changes nothing:
      ```ruby
      def perform(import)
        Ixport.run_import(import)
        raise Ixport::ImportFailed, import.error_message if import.failed?
      end
      ```
    - When `enqueue` raises, the error is reported through Rails' error reporter, the import is marked pending again, and the person is taken back to its preview page with the message "This import did not start. Run it again.", where "Run import" can be pressed again.
    - When the job never runs, the import stays running and its page shows "This import is running.". Once it has not changed for an hour, the page is titled "Import stalled" with the message "This import has stopped making progress.". Tell the developer this, and ask how they want such imports noticed.
23. When the developer wants to show a run's progress somewhere of their own, pass `reporter:` an object that answers all three of these, and ask the developer where the progress is shown:
    - `set_total(total)` is called once, before the first row, with the number of data rows.
    - `refuse(label:, reason:)` is called for each refused row, with a label such as "Row 4" and the refusal reason.
    - `advance` is called once after each row, saved or refused.
24. An import's column-matching, preview, run, result and records pages are visible only to the person who uploaded it, in the account it was uploaded in, while the import's `allow:` rule allows them. Anyone else, the same person in another account, and the same person once the rule refuses them, gets a not found response.

### An export

25. Ask the developer which of the app's records the export holds, such as products or customers. Do not pick one.
26. Ask the developer which columns the file can hold, in order, and the header a person should see for each, such as "SKU" for `sku`. For each column, ask whether it is an attribute of the record itself, an attribute of a related record such as the product's account name, or a value computed from the record. Do not decide which columns are exported.
27. Ask the developer which records the file holds, such as the current account's products, and in what order its rows go. Do not pick the scope or the order. An export that reaches every row of the table lets one account download another account's records.
28. Ask the developer whether the export is fixed or chosen. Do not pick one.
    - Fixed: every download holds every column from step 26, in the declared order.
    - Chosen: people in the current account save named templates that each pick some of those columns in an order of their own, and each template downloads only its picked columns.
29. Write the exporter class in `app/exporters/`, named after the record, inheriting from `Ixport::Exporter`. A fixed export and a chosen export use the same type of class:
    ```ruby
    class ProductExporter < Ixport::Exporter
      column :sku, label: "SKU"
      column :price_cents, label: "Price"
      column :name, label: "Account", through: :account

      def records
        account.products.includes(:account).order(:sku)
      end
    end
    ```
    - Call `column` once per column from step 26, in the order the columns appear in the file. `label:` is required and is that column's header in the file's first row.
    - For a chosen export, the labels are the choices in each column select on the template pages, in the declared order.
    - Each column's key must be unique within the exporter, because a template records its picked columns by key.
    - For an attribute of the record itself, the key is the attribute's name as a symbol.
    - For an attribute of a related record, pass `through:` the name of the association on the record, and the key is the attribute's name on the related record. A record whose related record is `nil` gets an empty cell in that column.
    - Define `records` to return the records from step 27, built from `person` or `account`, in the row order from step 27. The file has one row per record, in the order `records` returns them.
    - When any column uses `through:`, add `includes` for each association it names to `records`, so the download does not run one query per row.
    - `account` is `nil` when the app has no current account, so a `records` that calls a method on `account` fails in that case. Ask the developer whether that can happen in this app.
    - Never define `initialize` in an exporter. ixport builds the exporter with the signed-in person and the current account.
30. For a computed column from step 26, declare it with `column` under a key of your choosing and override `value` to return it, calling `super` for every other column:
    ```ruby
    def value(record, column)
      return record.price_cents / 100.0 if column.key == :price

      super
    end
    ```
    - `column.key` is the column's key as a symbol, and `column.label` is its header.
    - Ask the developer how the computed value is written, such as how many decimal places, rather than picking a format.
    - A template's download writes its cells through the same `value`, so a computed column is computed the same way in every template that picks it.
31. Every cell is written as the value's `to_s`, and a `nil` value is an empty cell. When the developer needs a date, time or amount written a particular way, compute that column in `value` as in step 30.
32. Ask the developer what key and title the export gets. The key is a short symbol that identifies the export, such as `:products`, and is also the fixed export's downloaded file name, such as `products.csv`. The title is what a person sees on the exports page, such as "Products".
33. Add the registration to the end of `config/initializers/ixport.rb`, and create the file if it does not exist. For a fixed export:
    ```ruby
    Ixport.register_export :products, title: "Products", exporter: "ProductExporter"
    ```
    For a chosen export, add `chosen: true`:
    ```ruby
    Ixport.register_export :products, title: "Products", exporter: "ProductExporter", chosen: true
    ```
    Pass `exporter:` the class name as a string, never the class itself, so the initializer does not load the class before the app's code is ready.

    Ask the developer whether every signed-in person may use this export, or only some. Do not decide who may. When only some may, pass `allow:` a rule that takes the signed-in person and the current account and returns true for a person who may use it, the same way as an import's rule in step 8:
    ```ruby
    Ixport.register_export :products, title: "Products", exporter: "ProductExporter", chosen: true,
      allow: ->(person, account) { ProductExportPolicy.new(person, account).show? }
    ```
    - A registration with no `allow:` is open to every signed-in person.
    - A person the rule refuses does not see the export on the exports page, and gets a not found response from its download and, for a chosen export, from its new template page, its template creation, and every one of its templates' download, edit, update and delete actions.
    - The rule covers the export as a whole. Every template of a chosen export is allowed or refused with it, and a template cannot carry a rule of its own.
34. Start the app. If it fails to boot with `Ixport::MissingExporter`, the message names the export key and the class name that does not exist. Fix the class name in the registration, or the class name or file name of the exporter, so the two match.
35. Visit `exports` under the path the engine is mounted under while signed in. The page shows the heading "Exports" and lists each registered export the signed-in person is allowed to use by its title, in the order the exports were registered. With no export registered, or none the person is allowed to use, it shows "No exports are set up yet." The engine's root page lists imports only and does not link to this page.
    - A fixed export's title links to its download.
    - A chosen export's title is not a link. Under it are the current account's templates for that export, ordered by name, each name linking to the template's download beside an "Edit" link, and then a "New template" button.
36. When the developer wants a link to the exports page or to one fixed export's download from the app's own pages, ask where the link goes. Build its URL with the engine's route helpers and the export's registered key:
    ```erb
    <%= link_to "Exports", ixport.exports_path %>
    <%= link_to "Download products", ixport.export_path(:products) %>
    ```
    The key must be one that is registered. An unregistered key, or one whose rule refuses the person, gets a not found response. When the export has an `allow:` rule, show the link only to people the same rule allows. `export_path` also downloads a chosen export with every declared column, although the exports page does not link to it.
37. A download builds the whole file within the same request, with no background job and no row limit, from the records `records` returns for the person downloading it, in the account current at that moment. This holds for a template's download too. Tell the developer that an export over a very large table makes that request slow.

### The templates of a chosen export

38. Pressing "New template" on the exports page opens the page titled "New <export title> template", with a back link to the exports page. It shows a required "Template name" field and one select per declared column, labelled "Column 1", "Column 2" and so on. Each select offers every column's label and "None". Pressing "Save template" saves the template and returns the person to the exports page.
39. The picked columns are saved in this way:
    - They are kept in the order of the selects, so "Column 1" is the file's first column.
    - A select left at "None" adds nothing.
    - A column picked in more than one select is kept once, at its first position.
    - A template with no picked column produces a file with an empty header row and one empty row per record.
40. A template belongs to the current account. Every person in that account whom the export's `allow:` rule allows sees it on the exports page and can download, edit or delete it. A person in another account, or one the rule refuses, gets a not found response. When the app has no current account, every template saved with no account is shared by every signed-in person with no account. Tell the developer this, and ask whether it is what they want.
41. A template's name link downloads a CSV holding only its picked columns, in its picked order, with each column's label as the header and one row per record from `records`. The file is named after the template's name, lower-cased with spaces and punctuation replaced by hyphens, such as `price-list.csv` for "Price list".
42. Pressing "Edit" opens the page titled "Edit <template name>", with the export's title under it and a back link to the exports page. It shows the same fields as the new template page, filled with the template's name and picked columns. Pressing "Save template" replaces the name and picked columns by the rules in step 39 and returns the person to the exports page.
43. The edit page's action menu has a Delete item. It deletes the template and returns the person to the exports page.
44. When the developer wants a link to one template's download or edit page from the app's own pages, ask where the link goes, and build it with the engine's route helpers and the template:
    ```erb
    <%= link_to template.name, ixport.export_template_path(template) %>
    <%= link_to "Edit", ixport.edit_export_template_path(template) %>
    <%= link_to "New template", ixport.new_export_template_path(:products) %>
    ```
    `new_export_template_path` takes the chosen export's registered key. An unregistered key, the key of a fixed export, or the key of an export whose rule refuses the person, gets a not found response.

### A sourced import

45. Ask the developer where the data comes from, such as another service's API, and where in the app's own code it is brought in. Do not pick either. ixport does not fetch the data, match it or save any record from it. The app's own code does all of that.
46. Ask the developer what key and title the source gets. The key is a short symbol that identifies the source, such as `:github_move`. The title is what a person sees for its imports on the engine's root page and their result pages, such as "GitHub move". Add the registration to the end of `config/initializers/ixport.rb`, and create the file if it does not exist:
    ```ruby
    Ixport.register_source :github_move, title: "GitHub move"
    ```
    Ask the developer whether every signed-in person may see this source's imports, or only some. Do not decide who may. When only some may, pass `allow:` a rule that takes the signed-in person and the current account, the same way as an import's rule in step 8:
    ```ruby
    Ixport.register_source :github_move, title: "GitHub move",
      allow: ->(person, account) { GithubMovePolicy.new(person, account).show? }
    ```
    - A registration with no `allow:` is open to every signed-in person.
    - A person the rule refuses does not see the source's imports under "Your imports", and gets a not found response from their result and records pages, including for imports opened for them before the rule refused them.
    - The rule is checked on the engine's pages only. `Ixport.open_import` does not check it.
    - A source has no class behind it, so the app's boot does not check it.
47. In the app's own code, at the point the data is brought in, open an import from the source for the person and account it belongs to:
    ```ruby
    import = Ixport.open_import(:github_move, person: current_user, account: current_account)
    ```
    - It saves the import at once, with the source's key, no file, no mapping, and the status running, and returns it.
    - `person:` and `account:` are the person and account whose "Your imports" list shows it. Pass `account: nil` when the app has no current account.
    - It raises `Ixport::UnknownSource`, with the message "Ixport has no source registered as <key>.", when no source is registered under the key. The message names the key, so fix the key in the call or in the registration so the two match.
48. A sourced import shows on the engine's pages this way:
    - The engine's root page lists it in the "Your imports" table among the person's other imports, newest first, with the source's title, its status and the date it was opened, and no file name. Its "Added" column holds the number of records recorded against it with `record_created`, whatever its status, and its "Updated" and "Refused" columns are empty.
    - Its title links to its result page, whatever its status.
    - While it is running, the result page is titled "Import running" with the message "This import is running." and no counts.
    - Once it has been running for an hour with no change to the import, the result page is titled "Import stalled", with the message "This import has stopped making progress." and the line "Rows saved before it stopped stay saved." Each `record_created` call counts as a change, so a sourced import shows as stalled only after an hour with nothing recorded against it.
    - A finished sourced import's result page shows the "Added" and "Updated" counts and no count of rows in a file, and, when it was ended with `finish!`, an "Ended" value with the time it ended.
    - A sourced import ended with `fail!` has the result page titled "Import failed", showing the reason as its error, the line "Rows saved before it stopped stay saved.", the "Ended" time and the "Added" and "Updated" counts.
    - A sourced import stopped with `stop!` has the result page titled "Import stopped", with the warning "This import stopped partway and needs to be finished.", a "Reason" value holding the stop reason, a "Stopped" value holding the time it stopped, and no counts. It never shows as stalled.
    - A sourced import undone with `undo!` has the result page titled "Import undone", showing the status "Undone", the "Ended" time and the "Added" and "Updated" counts, and no "Created" table. Under "Your imports" its status is "Undone" and its "Added" column is 0.
    - Its column-matching, preview and run pages get a not found response.
    - Its result and records pages are visible only to the person it was opened for, in the account it was opened in, while the source's `allow:` rule allows them. Anyone else gets a not found response.
49. Ask the developer where their code knows the work is done, where it can fail, and where it can stop partway to be carried on later, such as at another service's rate limit. Do not pick any of them. At each point, end or stop the import:
    ```ruby
    import.finish!
    import.fail!("GitHub refused the token")
    import.stop!("GitHub's rate limit was reached")
    ```
    - `finish!` ends the import as finished and `fail!(reason)` ends it as failed with the reason as its error. Both record the time it ended.
    - Ask the developer what reason a person should read for each failure or stop. Do not write one of your own. The reason is shown on the result page as written, and a stop reason is also shown under "Your imports".
    - `stop!(reason)` does not end the import. A stopped import can be stopped again, ended with `finish!` or `fail!`, or recorded against, which sets it back to running.
    - Once an import has finished, failed or been undone, `record_created`, `finish!`, `fail!` and `stop!` each raise `Ixport::ImportEnded`. Ask the developer whether the code that carries on the work can run after the import ended, and if it can, open a new import for that run with `Ixport.open_import` rather than rescuing the error.
    - An import that is never ended or stopped stays running, and its result page shows it as stalled once nothing has been recorded against it for an hour.
    - ixport gives the app no call for recording a sourced import's added and updated counts or its refused rows, so a finished sourced import's result page shows "Added" and "Updated" counts of 0, even though its "Added" column under "Your imports" counts the records recorded with `record_created`. Tell the developer this before they rely on those counts, and do not invent such a call.
50. Each call to `Ixport.open_import` opens a new import. Ask the developer how often their code brings data in, since every call adds one entry to that person's "Your imports".

### Records an import created

51. Ask the developer which records their own code creates while bringing data in, and where in that code each one is saved. Do not pick either. ixport records nothing on its own: rows added by a CSV import's run are not listed unless the app's code records them too.
52. Right after each such record is saved, record it against the import:
    ```ruby
    import = Ixport.open_import(:github_move, person: current_user, account: current_account)
    plan = Plan.create!(title: "Q3")
    import.record_created(plan)
    ```
    - The record must already be saved. An unsaved record has no id, and the call raises a database error.
    - Recording the same record against the same import again keeps one entry and raises nothing, so code that may run twice for the same record needs no check of its own.
    - It works on any import, sourced or uploaded, that has not finished, failed or been undone. On an import that has, it raises `Ixport::ImportEnded` with the message "This import has ended, so no more records can be recorded against it." and records nothing.
    - On a stopped import it sets the status back to running. On any other import it leaves the status as it is and updates the time the import last changed, so a sourced import shows as stalled only after an hour with nothing recorded against it.
    - It does not change the "Added" or "Updated" counts on the import's result page, or an uploaded import's counts under "Your imports". A sourced import's "Added" column under "Your imports" is the number of records recorded against it.
53. The import's result page shows the recorded records below everything else on it, whatever the import's status, in a section titled "Created":
    - It holds a table with the columns "Type" and "Records", one row per record class, ordered by class name.
    - "Type" holds the class's kind label, or the class name when no kind is registered, and "Records" holds how many records of that class were recorded against the import.
    - Each type links to the import's records page for that class. The result page itself does not list the records one by one.
    - When nothing has been recorded against the import, the section is not shown.
    - The records page is titled with the kind's label, or the class name, has a back link to the import's result page, and shows a table with one "Name" column holding one row per record of that class recorded against the import, in the order they were recorded.
    - A record whose class has a kind is listed by the name its kind returns, linked to the path its kind returns, or unlinked when that path is `nil`.
    - A record whose class has no kind is listed by its class name and id, such as "Plan 12", unlinked.
    - A record deleted since it was recorded is listed by its class name and id followed by "(deleted)", such as "Plan 12 (deleted)", unlinked, and the page still opens.
    - The records page is visible to exactly the people who may open the import's result page, and gets a not found response for anyone else. Build a link to it with the engine's route helper, the import and the class name, such as `ixport.import_record_path(import, "Plan")`.
54. For each class from step 51, ask the developer the label its row in the "Created" table and its records page are titled with, which attribute or text names one record, and which page of the app a record's name links to. Do not pick any of them. Add the registration to the end of `config/initializers/ixport.rb`, and create the file if it does not exist:
    ```ruby
    Ixport.register_kind "Plan", label: "Plans",
      name: ->(plan) { plan.title },
      path: ->(plan) { Rails.application.routes.url_helpers.plan_path(plan) }
    ```
    - Pass the class name as a string, so the initializer does not load the class before the app's code is ready. The class itself is also accepted.
    - Register the class the record is stored under, which for a single table inheritance subclass is its base class.
    - `name:` and `path:` are both required. Each takes the record and is called for every record on every visit to the class's records page, so neither may change anything.
    - The `path:` lambda has no view or request around it, so build the path with `Rails.application.routes.url_helpers`, never a bare route helper. Return `nil` to leave a record unlinked.
    - `label:`, `name:` and `path:` are shown to every person who may open the import's result and records pages, so ask the developer whether every such person may see each record's name and open its page.
    - Registering the same class again replaces its kind.
55. A kind has no class behind it to check, so the app's boot does not check it. A registration naming a class that does not exist is never used, so that class's row in the "Created" table shows its class name and its records page lists them by class name and id.

### Importing into a chosen record

56. Ask the developer whether the import adds its rows to one record the person picks, such as the questions of one quiz, and from which page of the app the person starts it. Do not decide either. Link to the upload page with that record's Global ID as `target`:
    ```erb
    <%= link_to "Import questions", ixport.new_import_path(key: :quiz_questions, target: @quiz.to_global_id) %>
    ```
    - The import keeps that record through upload, mapping, preview, run and result.
    - A link naming a record that does not exist gets a not found response.
    - A link with no `target` opens an import with no chosen record.
57. In the importer, read the chosen record as `target` inside `records`:
    ```ruby
    def records
      target.questions
    end
    ```
    `target` is `nil` for an import opened with no chosen record, so a `records` that calls a method on `target` fails in that case. Ask the developer whether the import is ever opened without one.
58. Anyone can edit the link to name any record of any class, so the registration's `allow:` rule decides which records a person may import into. Ask the developer which records each person may import into. Do not decide. Write the rule with a third argument, which is the chosen record, or `nil` when there is none:
    ```ruby
    Ixport.register_import :quiz_questions, title: "Quiz questions", importer: "QuizQuestionImporter",
      allow: ->(person, account, quiz) { quiz.nil? || (quiz.is_a?(Quiz) && quiz.account == account) }
    ```
    - Check the record's class as well as its owner, since the link can name a record of any class.
    - A link or upload naming a record the rule refuses gets a not found response, and so does every page of an import whose chosen record it refuses.
    - The engine's root page calls the rule with `nil`, so a rule that refuses `nil` hides the import from that page, and hides every past import of it from "Your imports", including those opened for a chosen record. Those imports' pages still open from a direct link while the rule allows their chosen record.

### Refusing a whole file

59. Ask the developer whether a file with any refused row should save nothing, so a partial import never leaves only some of a file's rows added. Do not decide. When it should, add `refuse_whole_file: true` to the registration:
    ```ruby
    Ixport.register_import :quiz_questions, title: "Quiz questions", importer: "QuizQuestionImporter", refuse_whole_file: true
    ```
60. While any row is refused, the preview page offers no "Run import" button and shows "This import saves no row while any row is refused. Fix the refused rows in the file and upload it again." A run of such a file, within the request or in the background, saves no row, records each refused row, and counts no row added or updated.
61. When every row is valid, every row is saved as in step 17. When the run stops on an error, every row it saved and every refusal it recorded is undone, the import is marked failed with the error's message, and it counts no row added or updated.

### Undoing an import

62. Ask the developer where in their own code the records an import brought in are removed, such as an action that reverses a move from another service, and what happens to each record there, such as deleting it or restoring what it replaced. Do not pick either. `undo!` deletes none of the app's records and reverses no change, so the app's own code must do that first.
63. Once the app's own code has removed what the import brought in, mark the import undone:
    ```ruby
    import.undo!
    ```
    - It removes every record recorded against the import with `record_created` from the import's list, and ends the import as undone with the time it ended, in one transaction.
    - It works on an import of any status, including one that has finished, failed or already been undone, so the app's code needs no check of its own before calling it.
    - Once an import is undone, `record_created`, `finish!`, `fail!` and `stop!` each raise `Ixport::ImportEnded`, so bring the data in again by opening a new import with `Ixport.open_import`.
    - Call `undo!` after the app's own removal has succeeded, and inside the same transaction when the removal runs in one, so an import is never marked undone while its records remain.
64. Use `import.undone?` where the app's own code must know whether an import was undone, such as to hide an "Undo" button the app shows for it. Ask the developer where that button goes and who may press it. Do not decide either. ixport has no page or button of its own that undoes an import.
65. An undone import shows on the engine's pages this way:
    - Its result page is titled "Import undone", shows the status "Undone" and the "Ended" time, and shows no "Created" table, since its list of created records is empty.
    - Its result page still shows the "Added" and "Updated" counts it had, and, for an uploaded import, the "Rows in file" count and its refused rows.
    - Under "Your imports" its status is "Undone". A sourced import's "Added" column is 0, and an uploaded import's "Added", "Updated" and "Refused" columns are empty.
    - An undone uploaded import's preview page redirects to its result page, and pressing "Run import" for it saves nothing.

## Conventions

- Every registration names an importer or exporter class that exists. The app refuses to boot otherwise, so never register an import or export before its class is written.
- Each import key, each export key and each source key is registered once. Registering the same key a second time replaces the first registration.
- Every importer declares `match_on` with at least one field and defines `records`.
- Every exporter declares at least one `column` and defines `records`.
- `records` is always scoped to the `person` or `account` the developer chose, never left to the whole table without the developer saying so.
- An importer inherits from `Ixport::Importer` directly and declares all of its own fields and its own match field. An exporter inherits from `Ixport::Exporter` directly and declares all of its own columns. None of these is inherited by a class that inherits from another importer or exporter.
- An exporter that overrides `value` calls `super` for every column it does not compute.
- When a record's attribute or association is renamed or removed, update the matching `field`, `match_on` and `column` lines in the same change.
- When an importer or exporter class is renamed, update its `importer:` or `exporter:` string in `config/initializers/ixport.rb` in the same change.
- When an import's or export's key is changed, update every link to its upload page or download in the same change.
- Past imports record their import's key, and sourced imports record their source's key. Before changing an import's or a source's key or removing its registration, tell the developer that past imports under the old key drop off "Your imports" on the engine's root page, and that their pages get a not found response, and ask what should happen to those imports.
- When a source's key is changed, update every `Ixport.open_import` call that names it in the same change.
- When a class with a registered kind is renamed, update its `Ixport.register_kind` line in the same change. Before renaming or removing any class whose records were recorded with `record_created`, tell the developer that the records already recorded under the old class name keep that name, and that the records page for that name raises an error once no class has that name, and ask what should happen to those records.
- End a sourced import only with `finish!` or `fail!`, stop it only with `stop!`, and undo an import only with `undo!`. Never write an import's status, its end or stop times or its stop reason directly, and never delete its created records directly.
- `undo!` only marks the import undone. Removing or reversing the app's own records it brought in is always the app's own code's job, done before `undo!` is called.
- Call `record_created` only after the record is saved, and never write a table, model or page of the app's own for the records an import created. The engine counts them on the import's result page and lists them on its records pages.
- An import's chosen record is only ever trusted through its registration's three-argument `allow:` rule. Never look one up from a parameter in the app's own code.
- Every engine page first runs the before actions of the app controller ixport's pages inherit from, which is set by `ixport-install`, so a person that controller turns away never reaches an import or export. Among the people it lets through, who may use an import or export is decided only by its `allow:` rule. Never write a before action, a policy check or a redirect in front of the engine's pages.
- When an import or export has an `allow:` rule, every link to it from the app's own pages is shown only to people the same rule allows.
- Saved templates record a chosen export's key and its picked column keys. Before changing a chosen export's key, removing its registration, or changing it to fixed, ask the developer what happens to the templates already saved for it:
  - A template whose export key is no longer registered no longer shows on the exports page, and opening its download or edit page raises an error.
  - A template whose export is changed to fixed no longer shows on the exports page, and its download and edit links still work.
- When a chosen export's column key is renamed or removed, saved templates that picked it drop that column from their downloads without saying so. Tell the developer before making that change.
- Never write an upload form, a column-matching form, a preview page, a run action, a result page, an exports page, a CSV download action, a template form or model, or a controller for them in the app. The engine serves all of them.
- The app's own runner only starts a job, and the job only calls `Ixport.run_import`. Never write a job that reads the file, matches rows or saves records itself.
- When the app's own runner class is renamed, tell the developer that the class name `ixport-install` set must be changed in the same change.
- Never wrap `Ixport.run_import` in a rescue, a transaction or a retry of the app's own. It records its own failure, keeps the rows saved before it, and reports the error.
- Installing ixport, running the update generator for the export templates table, the background runner's column, the failed import's error column, the `target` and `source` columns of `ixport_imports`, the `ended_at`, `stopped_at` and `stop_reason` columns of `ixport_imports`, or the table of the records an import created, subscribing an error service to Rails' error reporter, mounting the engine, the tables an import, its refused rows, the records it created and export templates are stored in, file storage, sign-in, how the current person and account are found, the layout, the inline row limit, which of the app's controllers the engine's pages inherit from, and choosing whether imports run within the request, through wallflower or through the app's own runner class are out of scope for this local and belong to `ixport-install`.
