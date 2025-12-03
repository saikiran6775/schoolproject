# School Management System

Multi-instance, reusable template-based platform designed to deploy fully isolated school applications.

## Development

### Web App
To run the web app locally:

```bash
cd apps/web-app
npm install
npm run dev
```

### Backend
The backend code is located in `backend/`. It currently consists of Supabase client initialization and service stubs.

## Project Structure
- `apps/web-app`: React + Vite + Tailwind frontend.
- `backend`: Backend logic and API clients.
- `supabase`: Database schema and seeds.
- `scripts`: Utility scripts.
- `config`: Instance configuration.
