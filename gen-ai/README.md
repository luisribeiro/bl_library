# Task Management API

A Ruby on Rails API-only application for task management built with Hexagonal Architecture (Ports and Adapters), featuring user authentication, CRUD operations for tasks, comprehensive testing, and Swagger documentation.

## Overview

This application provides a RESTful API for managing tasks. Users can create, read, update, and delete tasks. Each task has a title, description, status (todo, doing, done), and due date. Tasks are associated with authenticated users.

## Technology Stack

- **Ruby**: 3.3.6
- **Rails**: 7.2.0
- **Database**: PostgreSQL
- **Authentication**: Devise Token Auth
- **Testing**: RSpec with SimpleCov
- **Documentation**: Swagger (rswag)
- **Linting**: Rubocop
- **Containerization**: Docker & Docker Compose

## Architecture

This application follows Hexagonal Architecture (Ports and Adapters) principles while maintaining Rails conventions:

### Directory Structure

```
app/
├── domain/              # Core business logic (entities, value objects)
│   ├── entities/
│   └── value_objects/
├── application/         # Use cases and services
│   ├── use_cases/
│   └── ports/
├── infrastructure/      # Adapters (Rails-specific)
│   └── adapters/
│       └── repositories/
├── controllers/         # Rails controllers (standard location)
│   └── api/v1/
└── models/              # ActiveRecord models (standard location)
```

### Architecture Layers

1. **Domain Layer**: Contains business entities and value objects with pure business logic
2. **Application Layer**: Contains use cases and defines ports (interfaces) for repositories
3. **Infrastructure Layer**: Implements adapters (repositories) that connect domain logic to Rails/ActiveRecord
4. **Controllers**: Handle HTTP requests and delegate to use cases
5. **Models**: Thin ActiveRecord models focused on persistence

## Setup Instructions

### Prerequisites

- Docker and Docker Compose installed
- Ruby 3.3.6 (if running locally)
- PostgreSQL (if running locally)

### Using Docker (Recommended)

1. Clone the repository and navigate to the project directory:
```bash
cd gen-ai
```

2. Build and start the containers:
```bash
docker-compose up --build
```

3. Set up the database:
```bash
docker-compose exec web rails db:create
docker-compose exec web rails db:migrate
docker-compose exec web rails db:seed
```

4. The API will be available at `http://localhost:3000`

### Local Setup

1. Install dependencies:
```bash
bundle install
```

2. Set up the database:
```bash
rails db:create
rails db:migrate
rails db:seed
```

3. Start the server:
```bash
rails server
```

## Running the Application

### With Docker

```bash
docker-compose up
```

### Locally

```bash
rails server
```

The API will be available at `http://localhost:3000`

## API Endpoints

All endpoints are versioned under `/api/v1`

### Authentication

- `POST /api/v1/auth/sign_up` - Register a new user
- `POST /api/v1/auth/sign_in` - Login

### Tasks

- `GET /api/v1/tasks` - List all tasks for authenticated user
- `GET /api/v1/tasks/:id` - Get a specific task
- `POST /api/v1/tasks` - Create a new task
- `PUT /api/v1/tasks/:id` - Update a task
- `DELETE /api/v1/tasks/:id` - Delete a task

### Authentication Headers

After signing in, include these headers in subsequent requests:
- `access-token`
- `client`
- `uid`

## Testing

### Run all tests

```bash
bundle exec rspec
```

### Run with coverage

```bash
COVERAGE=true bundle exec rspec
```

Coverage reports will be generated in the `coverage/` directory.

### Test Structure

- `spec/models/` - Model tests
- `spec/domain/` - Domain entity and value object tests
- `spec/application/` - Use case tests
- `spec/infrastructure/` - Repository adapter tests
- `spec/controllers/` - Controller tests (primary test coverage)
- `spec/requests/` - API documentation specs (excluded from normal runs)

**Note:** Request specs use rswag DSL for Swagger documentation and are automatically excluded from normal test runs. Controller specs provide the functional test coverage.

### Current Test Results

- **62 examples, 0 failures**
- **Coverage: 81.18% (220/271 lines)**

## API Documentation

Swagger documentation is available at:
- `http://localhost:3000/api-docs`

### Generate Swagger Documentation

To generate the Swagger documentation:

```bash
bundle exec rake swagger:generate
```

This command uses `--dry-run` mode to generate documentation without actually executing the request specs. The swagger documentation is generated from `spec/requests/**/*_spec.rb` files using rswag annotations.

## Code Quality

### Run Rubocop

```bash
bundle exec rubocop
```

### Auto-fix issues

```bash
bundle exec rubocop -a
```

## Seed Data

The application includes seed data with Harry Potter universe users and tasks:
- Harry Potter
- Hermione Granger
- Ron Weasley

Each user has associated tasks with various statuses.
