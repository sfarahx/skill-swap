Skill Swap - INFS4104 project
Database: local SQLite (sqflite). No Firebase / internet needed.

PACKAGES (pubspec.yaml)
Under "dependencies" the project needs:
  sqflite
  path
  sqflite_common_ffi_web
Install them with:
  flutter pub add sqflite path sqflite_common_ffi_web
  flutter pub get

RUNNING ON ANDROID / iOS / EMULATOR
  flutter run
No extra steps. The database file is created on the first launch.

RUNNING IN CHROME (web)
1) Create the two web files once (they go in the web folder):
     dart run sqflite_common_ffi_web:setup
   This creates web/sqlite3.wasm and web/sqflite_sw.js.
   (They are already included in the submitted web folder.)
2) Always run on the same port, because the web database is stored per port:
     flutter run -d chrome --web-port 8080
3) To reset the database in Chrome: DevTools > Application >
   Storage > "Clear site data", then reload.

DEMO ACCOUNTS (created automatically on the first launch)
All use the password: 123456
  sara@email.com    (has one pending request from Alex to accept)
  alex@example.com
  maya@example.com
  layla@example.com
  omar@example.com
New users can also be created with "Sign up".

HOW THE DATA IS STORED (lib/database_helper.dart)
  users  - account details and password
  skills - skills a user offers or wants
  swaps  - swap requests and their status (Pending / Accepted / Declined)
