# SafeLab · Flutter

SafeLab is a laboratory cold-chain monitoring app. This repository is its Flutter version, built from the native Android app `safelab-mobile-app` (tag `av2-v2.5.3`) and connected to the SafeLab REST API.

## Implemented

- Sign-in with email or username against the SafeLab API, with messages for wrong credentials, inactive accounts and network failures.
- Bottom navigation and More menu according to the effective permissions of the user.
- Dashboard with the counts of the organization, shortcuts and the latest alerts.
- Read-only lists and details of sensors, alerts, incidents, equipment, maintenance history, facilities, assets, compliance, remote devices, commands, reports and the audit trail, with search and status filter.
- CSV export of the records a list shows, copied to the clipboard.
- Actions on alerts, incidents and compliance rules, and simulated remote commands, according to permissions and status.
- Registration of sensors, incidents, maintenance, equipment and reports; edition of sensors, equipment and maintenance; deletion of sensors and equipment.
- Automatic data updates while the app is in use.
- Read-only copy of sensors, equipment and alerts, shown while the connection fails.
- Registration of a company or with an invitation code, after accepting the draft Terms and Conditions.
- Profile with edition of personal data.
- For the general manager: employees, invitations, permissions, assigned equipment and sensors, and the subscription.
- Console for the platform administrator: companies, accounts, subscriptions, receipts and activity.
- Sign out.
- Light and dark themes, in English and Spanish.

The app shows no sample data.

## Running

```
flutter pub get
flutter run
```

The app uses the production API, `https://safelab-platform-api.onrender.com/api/v1`, and needs an existing active account. The first request may take longer while the server wakes up. Android is the supported platform.

`flutter test` uses simulated data and never calls that API. It includes the accessibility guidelines of `flutter_test` (touch targets, labels and contrast) on the main screens in both themes, and text at 200 % on a narrow screen.

To give the app to testers, see [docs/distribution.md](docs/distribution.md).

## Session

- The access token is kept only in memory. It is never stored or logged, so closing the app requires signing in again.
- A session starts once the sign-in and the user data (`/integration/bootstrap`) have both succeeded. Answers that belong to an earlier session are ignored.
- Signing out leaves the app at once and asks the server to revoke the token.
- What each person sees comes from the permissions sent by the server, which checks them again on every request.

## Registration and terms

A company registers with its general manager, and an employee joins with the code of an invitation, which gives their email. The new account stays pending until it is verified: the API has no endpoint to activate it, so the app only shows its reference.

Nothing is sent until the person accepts the Terms and Conditions. The app requires it; the API does not store the acceptance. The terms are a **draft**, in English and Spanish (`lib/identity_access/domain/terms.dart`), with details still to be filled in between square brackets, and the screen says so. Tests fail if one language is marked as final while a bracket remains, or if the two languages stop having the same parts, references and missing details.

## Data updates

The app asks for `/integration/bootstrap` again when you move between screens or lists, when you return to the app, and every 15 seconds while it is in the foreground. There is never more than one request on its way, and none in the background or after signing out.

- If an update fails, the data on screen stays and a message offers to retry. The next automatic update also clears it.
- Each update brings the current permissions: tabs, sections and records that are no longer allowed disappear.
- If the server no longer accepts the session (expired, or inactive account), the app returns to the sign-in screen and says why.

## Actions

Lists offer an "Actions" menu on the records the person may change, with the routes and notes of the Android app:

| Records | Actions | Permission |
|---|---|---|
| Alerts | Acknowledge · Resolve alert · Escalate | `alerts.acknowledge` · `incidents.resolve` · `incidents.create` |
| Incidents | Investigate · Resolve incident · Close incident | `incidents.resolve` |
| Compliance rules | Pause rule · Activate rule | `compliance.manage` |
| Remote devices | Start · Stop · Reset, after confirming | `actuation.execute` |

Remote commands are simulated by the API: no equipment is operated. Active alerts can also be acknowledged with one tap below the lists of Alerts.

- A change is sent once and never repeated automatically. Nothing else can be sent until it finishes.
- Only a new read of the data shows the result. An update that was already on its way does not count.
- If the change was saved but that read fails, the app says "Saved; the list could not be updated."
- If the connection fails while sending, the app warns that the change may have been saved.
- A rejected change shows the reason given by the server.

## Adding, editing and deleting

| Screen | Adds | Edits | Deletes | Permission |
|---|---|---|---|---|
| Sensors | Add sensor | Configure / reading | yes | `sensors.configure` |
| Alerts | Create incident | | | `incidents.create` |
| Equipment | Record maintenance | Edit maintenance (history) | | `maintenance.manage` |
| Facilities & assets, Equipment | Add equipment (Facilities & assets) | Edit | yes | `assets.manage` |
| Reports & analytics | Generate report | | | `reports.export` |

As in the Android app:

- A new record belongs to the first facility assigned to the person; without one nothing can be registered.
- A new sensor and a new maintenance belong to the first piece of equipment the person can see. A sensor starts as a temperature probe from 2 to 8 °C; maintenance is scheduled for today, with the person as responsible.
- "Description or notes" is stored as the location of new equipment, and is not sent for sensors and reports.
- Reports only register their data; no file is generated.
- Only the general manager chooses who is responsible for equipment. Other people become responsible for what they register.
- A new reading outside the limits makes the server raise an alert.
- Deleting asks for confirmation, and the server refuses while other records are linked.

A form keeps what was typed when the data is updated, when the connection is lost and when the server rejects it. An editor cannot be closed while it is saving.

## Profile and company administration

- The profile sends names, phone, age, city and job title. The API does not accept a new email, so the app never sends it. Age goes from 18 to 120, and an empty one is not sent.
- "Users & permissions" and "Subscription & billing" are for the general manager.
- An invitation reserves a seat, lasts 72 hours and is not sent by email: the app shows its code.
- Permissions and assigned resources are saved separately, replacing the previous ones. A role only receives the permissions the catalog allows.
- Leaving the editor of an employee with unsaved changes asks first. Updates of the data keep those changes.
- The server only accepts the assignment of sensors whose identifier starts with `sen-`, so a sensor created from the apps is rejected.
- Seats in use are active employees plus pending invitations, as in Android. The server also counts accounts that are not active yet, so it may reject an invitation while the app still shows seats.
- The subscription and its receipts are read only.

## Platform console

The platform administrator has four tabs: Overview, Organizations, Activity & audit and More (global users, subscriptions, settings, profile and sign out). The server sends the records of every company.

- A company shows its employees, equipment, sensors, remote devices, subscription, receipts, alerts, incidents and activity. "View all" opens the full list, with search, status filter and CSV.
- Equipment, sensors, alerts and incidents can be changed from the full lists.
- Two operations are not offered because the server cannot complete them for an account without a company: escalating an alert, and recording a sensor reading outside its limits (the reading would be saved without its alert and the request would fail).
- Settings are read only: the server has none, so the app shows the fixed values of the Android app.
- If an update fails, the message has no retry button; the app tries again on its own.

## Offline data

After each successful update, sensors, equipment and alerts are copied to a SQLite database on the device (`safelab_cache.db`), without passwords or tokens. It holds one user at a time.

- It is shown while the connection fails during an active session, limited to the current permissions, with the date of the data. Changes are not available then.
- It is deleted when signing out, when the server no longer accepts the session and when the app starts. Since the token is only kept in memory, the copy is never used to enter the app.
- Other lists keep showing what was loaded before the failure.

## CSV export

"Export CSV" copies to the clipboard the records that match the search and the status filter. The layout is the one of the Android app: up to 12 columns, taken from the first record of the list, with every value quoted. Passwords, tokens and the identifiers of assigned resources are never included.

Spreadsheet programs may run a text as a formula. Unlike Android, the app puts an apostrophe, which may be visible in the cell, before:

- a text that starts with `=`, `+`, `-` or `@` (also in their full-width forms), even after spaces, control or invisible characters;
- a text that starts with a control character, such as a tab or a line break;
- the same signs right after a tab or a line break inside a text, where pasting could start another cell.

Numbers are not changed, negative ones included, even when the server sends them as text. This covers comma-separated text and pasting; a spreadsheet told to split at another character, such as `;`, is not covered.

**The copied text stays in the clipboard of the device after signing out or closing the app**, where other apps may read it, until something else is copied or the system clears it.

## Architecture

```
lib/
  app/                # Composition, shared state, navigation and visual theme
  identity_access/    # Session, sign-in, registration, terms, the company's users
                      # and the platform console
  user_profiles/      # Profile and its edition
  subscription_billing/ # Plan, seats and receipts
  dashboard_insights/ # Dashboard screen
  sensor_monitoring/  # One folder per bounded context: how its records are
  alerts_incidents/   # listed and, where Android has them, its rules
  facility_assets/
  equipment_maintenance/
  environmental_compliance/
  remote_actuation/
  reporting_analytics/
  audit_traceability/
  shared/             # Records, synchronization, offline copy, ports, HTTP and
                      # SQLite adapters, list and detail screens, widgets
assets/               # SafeLab logo
android/              # Android project
web/                  # Web entrypoint of the earlier prototype (not supported)
```

## Languages

English (`en_US`) is the default and Latin American Spanish (`es_419`) can be selected in the app.

- Texts of the app are written next to the widget that shows them, as `state.t('English', 'Español')`.
- Texts and date formats of Flutter's own widgets come from the official `flutter_localizations` delegates of the Flutter SDK (see `lib/app/app_localizations.dart`).

The theme and the language are stored on the device (SQLite) and kept after restarting the app and after signing out.

## State management

The app uses only `StatelessWidget`, `StatefulWidget` and `setState`.

- `SafeLabApp` (`lib/app/app.dart`) owns the shared state: one `SafeLabState` (`lib/app/app_state.dart`) with the data of the signed-in user, the theme and the language.
- `SafeLabState` is plain Dart and never changes. Each operation returns the next state, which `SafeLabApp` applies with `setState`.
- Screens receive the state through their constructors and ask for changes through callbacks such as `onSignIn` or `onSignOut`.
- State used by a single screen stays in that screen: the sign-in form, the search and filter of a list, or the selected tab and open screens of `SafeLabShell`.
- Session rules are plain Dart in `SessionService`, which holds the token and does not depend on Flutter.
- `SyncController` is plain Dart too. It decides when to update and reports changes through a callback; `SafeLabShell` creates it, tells it when the app changes between foreground and background, and disposes it.
- `SafeLabShell` sends one change at a time through `SafeLabApp`, which closes the session if the server no longer accepts it.
- `OfflineData` is plain Dart and holds the rules of the offline copy; SQLite is an adapter behind the `OfflineCache` port.

## Reference

Original project: `meditrack-mobile-app-1acc0238-2620-4949/safelab-mobile-app` · tag `av2-v2.5.3`.

## Licensing

Coursework prototype derived from the SafeLab interface assets. See `LICENSE`.
