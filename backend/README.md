# Library Management System - Backend API

A Ruby on Rails API for managing library books, borrowings, and users. Built with Clean Architecture principles.

## Technology Stack

- **Ruby**: 3.3.0
- **Rails**: 8.0 (API-only)
- **Database**: PostgreSQL 16
- **Authentication**: Devise + devise-jwt (JWT tokens)
- **Testing**: RSpec, FactoryBot, SimpleCov
- **Documentation**: Swagger/OpenAPI via rswag
- **Linting**: Rubocop

## Architecture

This application follows **Clean Architecture** principles with clear separation of concerns:

```
app/
├── domain/                    # Core Business Logic (no external dependencies)
│   ├── entities/              # Business objects (Book, User, Borrowing)
│   ├── value_objects/         # Immutable values (Isbn, Role, DueDate)
│   └── errors/                # Domain-specific errors
│
├── application/               # Application Business Rules
│   ├── use_cases/             # Business operations (CreateBook, BorrowBook, etc.)
│   └── ports/                 # Repository interfaces (contracts)
│
├── infrastructure/            # Frameworks & Drivers
│   └── repositories/          # PostgreSQL implementations
│
├── controllers/               # HTTP Interface Adapters
│   └── api/v1/               # REST API controllers
│
├── serializers/               # Response formatting (JSON:API)
│
└── models/                    # ActiveRecord (persistence only)
```

### Why Clean Architecture?

1. **Testability**: Business logic can be tested without frameworks
2. **Independence**: Core domain is isolated from external concerns
3. **Flexibility**: Easy to swap databases or frameworks
4. **Maintainability**: Clear boundaries and responsibilities

## Getting Started

### Prerequisites

- Docker and Docker Compose
- OR Ruby 3.3.0 and PostgreSQL 16

### Environment Setup

First, create your `.env` file from the example:

```bash
cp .env.example .env
```

Then configure the variables in `.env`. Here are the key differences for Docker vs Local:

**Required variables:**

| Variable | Description | Docker | Local |
|----------|-------------|--------|-------|
| `DATABASE_HOST` | PostgreSQL host | `db` | `localhost` |
| `DATABASE_PORT` | PostgreSQL port | `5432` | `5432` |
| `DATABASE_NAME` | Database name | `library_development` | `library_development` |
| `DATABASE_USERNAME` | Database user | `library` | `library` |
| `DATABASE_PASSWORD` | Database password | `library_password` | `library_password` |
| `DEVISE_JWT_SECRET_KEY` | JWT signing key | Generate with `rails secret` | Generate with `rails secret` |
| `REDIS_CACHE_URL` | Redis URL for cache | `redis://redis:6379/0` | `redis://localhost:6379/0` |
| `SIDEKIQ_REDIS_URL` | Redis URL for Sidekiq | `redis://redis:6379/1` | `redis://localhost:6379/1` |

**Optional variables (with defaults):**

| Variable | Description | Default |
|----------|-------------|---------|
| `RAILS_ENV` | Rails environment | `development` |
| `RAILS_MAX_THREADS` | Max database connection pool size | `5` |
| `RAILS_MIN_THREADS` | Min database connection pool size | `5` |
| `WEB_CONCURRENCY` | Number of Puma workers | `1` |
| `PORT` | Server port | `3000` |
| `REDIS_POOL_SIZE` | Redis connection pool size | `5` |
| `APP_HOST` | Application host | `localhost` |
| `MAILER_FROM` | Email sender address | `onboarding@resend.dev` |
| `RESEND_API_KEY` | Resend API key for emails | - |
| `SENTRY_DSN` | Sentry DSN for error tracking | - |
| `SENTRY_TRACES_SAMPLE_RATE` | Sentry traces sample rate (0.0 to 1.0) | `1.0` |
| `SENTRY_PROFILES_SAMPLE_RATE` | Sentry profiles sample rate (0.0 to 1.0) | `1.0` |
| `RAILS_LOG_LEVEL` | Log level | `info` |

### Running with Docker (Recommended)

```bash
# Start the services
docker-compose up --build

# In another terminal, setup the database
# Option 1: Load schema directly (faster, recommended for fresh databases)
docker-compose exec web rails db:create db:schema:load db:seed

# Option 2: Run migrations sequentially (useful for understanding schema evolution)
docker-compose exec web rails db:create db:migrate db:seed
```

The API will be available at `http://localhost:3001`

**Note**: When using Docker, set `DATABASE_HOST=db` in your `.env` file (the service name from docker-compose.yml).

**Note**: Both `db:schema:load` and `db:migrate` achieve the same result. `db:schema:load` is faster as it loads the schema directly from `schema.rb`, while `db:migrate` runs each migration sequentially. After `db:schema:load`, all migrations are automatically marked as applied in `schema_migrations`, so running `db:migrate` afterwards won't re-run them.

### Running Locally

```bash
# Install dependencies
bundle install

# Setup database
# Option 1: Load schema directly (faster, recommended for fresh databases)
rails db:create db:schema:load db:seed

# Option 2: Run migrations sequentially (useful for understanding schema evolution)
rails db:create db:migrate db:seed

# Start the server
rails server
```

The API will be available at `http://localhost:3000`

## API Documentation

Swagger UI is available at:
- Docker: `http://localhost:3001/api-docs`
- Local: `http://localhost:3000/api-docs`

### Main Endpoints

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| GET | `/api/v1/health` | Health check | No |
| POST | `/api/v1/auth/signup` | Register user | No |
| POST | `/api/v1/auth/login` | Login | No |
| DELETE | `/api/v1/auth/logout` | Logout | Yes |
| GET | `/api/v1/books` | List books (optional `q` parameter for search) | No |
| GET | `/api/v1/books/:id` | Get book | No |
| POST | `/api/v1/books` | Create book | Librarian |
| PUT | `/api/v1/books/:id` | Update book | Librarian |
| DELETE | `/api/v1/books/:id` | Delete book | Librarian |
| GET | `/api/v1/borrowings` | List borrowings (see notes below) | Yes |
| POST | `/api/v1/borrowings` | Borrow book | Member |
| PATCH | `/api/v1/borrowings/:id/return` | Return book | Librarian |
| GET | `/api/v1/dashboard` | Library metrics (counts only) | Librarian |

### Borrowings Endpoint

The `GET /api/v1/borrowings` endpoint behavior varies by role:

| Role | What is returned | Ordering |
|------|------------------|----------|
| **Librarian** | All borrowings | By due date (ascending) |
| **Member** | Only their own borrowings | Active first (by due date), then returned (by return date desc) |

**Query Parameters:**
- `status` - Filter by status: `active`, `overdue`, or `returned`
- `page` - Page number (default: 1)
- `per_page` - Items per page (default: 20, max: 100)

**Examples:**
```bash
# Get all overdue borrowings (librarian sees all, member sees own)
GET /api/v1/borrowings?status=overdue

# Get active borrowings
GET /api/v1/borrowings?status=active

# Get returned borrowings with pagination
GET /api/v1/borrowings?status=returned&page=2&per_page=10
```

### Dashboard Endpoint

The `GET /api/v1/dashboard` endpoint is **librarian-only** and returns aggregated metrics:

```json
{
  "data": {
    "type": "librarian_dashboard",
    "attributes": {
      "total_books": 150,
      "total_borrowed": 45,
      "due_today_count": 8,
      "overdue_count": 12
    }
  }
}
```

**Note:** Members should use `GET /api/v1/borrowings` with status filters to view their borrowing data.

### Postman Collection

A Postman collection is available at `postman/Library_API.postman_collection.json` with all endpoints pre-configured.

### Authentication

The API uses JWT tokens. After login, include the token in the Authorization header:

```
Authorization: Bearer <your_token>
```

### Roles

- **Member**: Can browse books, borrow books, view own borrowings
- **Librarian**: Full access - manage books, process returns, view all borrowings and overdue items

## Demo Data (Seeds)

The seeds create a Harry Potter themed library:

### Users

| Email | Password | Role |
|-------|----------|------|
| irma.pince@hogwarts.edu | hogwarts123 | Librarian |
| harry.potter@hogwarts.edu | hogwarts123 | Member |
| hermione.granger@hogwarts.edu | hogwarts123 | Member |
| ron.weasley@hogwarts.edu | hogwarts123 | Member |

### Books

The library is stocked with magical books including:
- Fantastic Beasts and Where to Find Them
- Quidditch Through the Ages
- Hogwarts: A History
- Advanced Potion-Making
- The Dark Forces: A Guide to Self-Protection
- And more...

## Testing

Run tests with the test environment:

### Locally
```bash
RAILS_ENV=test bundle exec rspec
```

### With docker
```bash
docker-compose up
docker exec -it backend-web-1 bundle exec rspec
```

**Note**: RSpec automatically sets `RAILS_ENV=test`, so `bundle exec rspec` also works.

Additional options:

```bash
# Run with coverage report
COVERAGE=true bundle exec rspec

# Run specific test file
bundle exec rspec spec/models/book_spec.rb

# Run specific test
bundle exec rspec spec/models/book_spec.rb:10
```

Coverage report is generated in `coverage/index.html`

## Linting

```bash
# Check for offenses
bundle exec rubocop

# Auto-fix offenses
bundle exec rubocop -A
```

## Project Structure

```
backend/
├── app/
│   ├── application/           # Use cases and ports
│   ├── controllers/           # API controllers
│   ├── domain/                # Entities, value objects, errors
│   ├── infrastructure/        # Repository implementations
│   ├── models/                # ActiveRecord models
│   └── serializers/           # JSON serializers
├── config/                    # Rails configuration
├── db/
│   ├── migrate/               # Database migrations
│   └── seeds.rb               # Demo data
├── spec/                      # Test files
│   ├── application/           # Use case tests
│   ├── domain/                # Entity and value object tests
│   ├── models/                # Model tests
│   └── requests/              # Integration tests
├── swagger/                   # OpenAPI documentation
├── Dockerfile
├── docker-compose.yml
├── Gemfile
└── .rubocop.yml
```

### Sentry Configuration

To enable error tracking with Sentry:

1. Create a project at [sentry.io](https://sentry.io)
2. Get your DSN from the project settings
3. Add `SENTRY_DSN` to your `.env` file

For production, consider setting lower sample rates:
- `SENTRY_TRACES_SAMPLE_RATE=0.1` (10% of requests)
- `SENTRY_PROFILES_SAMPLE_RATE=0.1` (10% of requests)
