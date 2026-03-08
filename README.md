# Grace Fellowship Church Management System

A full-featured CMS built with HTML, TypeScript, Bootstrap 5, and Supabase.

## Getting Started

### Prerequisites
- Node.js 18+
- A Supabase account (https://supabase.com)

### Installation
```bash
npm install
```

### Configuration
```bash
cp .env.example .env
# Fill in your Supabase URL and anon key
```

### Run
```bash
npm run dev
```

## Project Structure
```
grace-fellowship-cms/
├── public/               # Frontend (HTML, CSS, JS)
│   ├── index.html        # Main app entry point
│   ├── css/styles.css
│   └── assets/
├── src/
│   ├── components/       # Reusable UI components
│   ├── pages/            # Page modules
│   ├── services/         # Supabase API layer
│   │   ├── members.service.ts
│   │   ├── giving.service.ts
│   │   └── events.service.ts
│   ├── types/            # TypeScript interfaces
│   │   └── database.ts
│   └── utils/helpers.ts
├── config/supabase.ts    # Supabase client setup
├── database/schema.sql   # Run in Supabase SQL editor
├── .env.example
├── package.json
└── tsconfig.json
```

## Database Setup
1. Create a new Supabase project
2. Open the SQL editor
3. Paste and run the contents of `database/schema.sql`

## Tech Stack
- Frontend: HTML5, Bootstrap 5, CSS3
- Logic: TypeScript
- Backend/DB: Supabase (PostgreSQL)
- Auth: Supabase Auth
- Hosting: Vercel / Netlify
