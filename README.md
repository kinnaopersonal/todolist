# Todo Trainer (Flutter)

A practice app for writing automated tests: registration, login, todo list, profile.

## Getting started
```bash
flutter pub get
flutter run
```

## Pre-defined user
`jonny` / `12345678` (John West) + 3 todo items. Created on the first launch after installation.
To reset the state: uninstall the app (or clear its data) and install it again.

## Validation rules and error messages
| Field | Rule | Message |
|---|---|---|
| Full Name | optional, 2-100 | Full name must be between 2 and 100 characters |
| Username | required, 4-10, unique (case-sensitive) | Username is required / Username must be between 4 and 10 characters / Username already exists |
| Password | required, 8-30 | Password is required / Password must be between 8 and 30 characters |
| Confirm password | required, equals Password | Confirm password is required / Passwords do not match |
| Item Name | required, up to 500 | Item name is required |
| Login | | Invalid username or password |

## flutter doctor
Every element listed below also has `Semantics(identifier: ...)` with the **same name as its ValueKey**
(requires Flutter 3.19+). On Android this becomes the native `resource-id`, so you can locate elements with:
```
By.id("login_username")                           // Selenium/Appium
AppiumBy.id("login_button")
new UiSelector().resourceId("add_item_button")    // UiAutomator2 selector
```
Notes:
- Dynamic ids use the item id: `todo_item_1`, `edit_item_2`, `todo_status_3`.
- Popup/dropdown options are also reachable: `status_option_Done`, `item_status_option_In Progress` (the id contains a space).
- For plain texts (`todo_name_<id>`, `login_error`) the visible text is exposed as `content-desc`, not `text`; text fields expose their value in `text`.
- **Validation errors:** every validated input has an error view with the id `<input id>_error`, shown only while the error is active:
  `register_full_name_error`, `register_username_error` (also "Username already exists"), `register_password_error`, `register_confirm_password_error`,
  `profile_full_name_error`, `profile_new_password_error`, `profile_confirm_password_error`, `item_name_field_error`.
  The text of the error is in `content-desc`. The login error keeps its id `login_error`.
- **Buttons:** all buttons (including dialog buttons such as `item_save_button`, `item_cancel_button`, `delete_confirm_button`) are wrapped in `MergeSemantics`,
  so the id, the label (`content-desc`) and the click action sit on one node.
- If an id looks attached to the wrong node, check the tree in Appium Inspector (or `adb shell uiautomator dump`).

## Behavior
- After registration, the login screen is shown (no automatic login).
- The session is persisted: after a restart the user stays logged in until Logout.
- Data (users, todos) is stored in SharedPreferences (local storage). Passwords are stored in plain text - this is a training app.
- Search is a case-insensitive substring match on the item name; grouping is by New / In Progress / Done.
