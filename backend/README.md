# Bluewell backend and Web Admin
Needs Node.js 22.13 or newer.

PowerShell:

    npm install
    $env:JWT_SECRET="replace-with-a-long-random-text"
    $env:ADMIN_EMAIL="admin@example.com"
    $env:ADMIN_PASSWORD="choose-a-strong-password"
    npm start

macOS/Linux: use `export NAME=value` instead of `$env:`.

Web Admin: http://localhost:3000. Android emulator API address: http://10.0.2.2:3000
(debug builds may need cleartext HTTP allowed; use HTTPS if deployed).

Not included yet: password reset, refresh tokens, login rate limiting, trends,
reminders, cycle data, and the Flutter-side connection.
