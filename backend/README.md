# The Bluewell — Web Admin Backend

A web-based administration interface for managing
health and wellness facilities in The Bluewell application.

## Technology Stack

- HTML5
- CSS3
- JavaScript
- Supabase Auth
- Supabase PostgreSQL
- Supabase JavaScript SDK

## Features

- Administrator login and logout
- Role-based access control
- View registered facilities
- Add and delete facilities
- Publish and unpublish verified facilities
- Database protection through Row-Level Security (RLS)

## Prerequisites

- Node.js and npm
- Internet connection
- Authorized administrator account

## Getting Started

From the project root, run:

```bash
npx http-server backend/public -a 127.0.0.1 -p 8080
```

Open the following URL in your browser:

http://localhost:8080

Log in using an authorized administrator account.

## Security

Administrator permissions are managed through the
Supabase `admin_roles` table. Database operations are
protected by Row-Level Security policies.

Administrator credentials must not be committed to
the repository.

## Project Information

- Application: The Bluewell
- Course: CSS3344 Mobile Application Development
- Group: 16