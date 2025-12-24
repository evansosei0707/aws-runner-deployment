# Fast Blog Frontend

A modern Vue 3 + Vite SPA for the FastAPI blog backend. Provides full blog management with JWT authentication.

## Features

- **Blog Management**: List, view, create, edit, and delete blog posts
- **User Authentication**: JWT-based login and signup
- **Protected Routes**: Auth-protected create, edit, and delete operations
- **Responsive Design**: Clean, modern UI with Tailwind CSS
- **API Integration**: Axios client with automatic token injection

## Setup

### Prerequisites

- Node.js 16+ and npm

### Installation

1. Install dependencies:
```bash
npm install
```

2. Create `.env.local` file (copy from `.env.example`):
```bash
cp .env.example .env.local
```

3. Configure environment variables:
```env
VITE_API_BASE_URL=http://localhost:8000
VITE_AUTH_TOKEN_KEY=auth_token
```

## Development

Start the dev server:
```bash
npm run dev
```

The app will be available at `http://localhost:5173`

### API Proxy

During development, API calls are proxied to `VITE_API_BASE_URL`. Make sure your FastAPI backend is running on `http://localhost:8000`.

## Build & Production

Build for production:
```bash
npm run build
```

Preview production build:
```bash
npm run serve
```

## Docker

Build and run with Docker:

```bash
docker build -t fast-blog-frontend .
docker run -p 80:80 fast-blog-frontend
```

To pass environment variables at runtime, build with:
```bash
docker build --build-arg VITE_API_BASE_URL=https://api.example.com -t fast-blog-frontend .
```

## Project Structure

```
src/
├── api/              # API client and endpoints
├── components/       # Reusable Vue components
├── composables/      # Vue composition functions (useAuth)
├── pages/            # Full page components
├── router/           # Vue Router configuration
├── App.vue           # Root component
└── main.js           # App entry point
```

## Pages & Routes

| Route | Component | Auth | Purpose |
|-------|-----------|------|---------|
| `/` | Home | - | Welcome page |
| `/blogs` | BlogList | - | List all blogs |
| `/blogs/:id` | BlogDetail | - | View single blog |
| `/blogs/new` | CreateBlog | ✓ | Create new blog |
| `/blogs/:id/edit` | EditBlog | ✓ | Edit existing blog |
| `/login` | Login | - | User login |
| `/signup` | Signup | - | User registration |

## API Endpoints Used

- `GET /` - Home greeting
- `GET /blogs` - List all blogs
- `GET /blogs/{id}` - Get blog detail
- `POST /blogs` - Create blog (auth required)
- `PUT /blogs/{id}` - Update blog (auth required)
- `DELETE /blogs/{id}` - Delete blog (auth required)
- `POST /token` - Login (JWT)
- `POST /users` - User registration

## Authentication

- JWT token stored in localStorage under `VITE_AUTH_TOKEN_KEY`
- Token automatically attached to requests via axios interceptor
- Protected routes redirect to `/login` if not authenticated
- Redirect to original page after successful login

## Notes

- CORS must be enabled on the FastAPI backend
- For production, configure exact allowed origins instead of `*`
- Use HTTPS in production with secure cookie options
