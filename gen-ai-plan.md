# Rails Task Management API - Implementation Plan

## Overview

Build a Ruby on Rails API-only application for task management with Hexagonal Architecture, authentication, Docker support, comprehensive testing, and API documentation.

## Technology Stack

- **Ruby**: 3.3.x (latest stable)
- **Rails**: 7.2.x (latest stable)
- **Database**: PostgreSQL
- **Authentication**: Devise Token Auth
- **Testing**: RSpec with SimpleCov
- **Documentation**: Swagger (rswag)
- **Linting**: Rubocop
- **Containerization**: Docker & Docker Compose

## Architecture: Hexagonal Architecture (Ports and Adapters)

### Directory Structure

```
gen-ai/
├── app/
│   ├── domain/              # Core business logic (entities, value objects)
│   │   ├── entities/
│   │   │   ├── user.rb
│   │   │   └── task.rb
│   │   └── value_objects/
│   ├── application/         # Use cases and services
│   │   ├── use_cases/
│   │   │   ├── tasks/
│   │   │   │   ├── create_task.rb
│   │   │   │   ├── update_task.rb
│   │   │   │   ├── delete_task.rb
│   │   │   │   └── list_tasks.rb
│   │   │   └── users/
│   │   │       └── authenticate_user.rb
│   │   └── ports/           # Interfaces/contracts
│   │       ├── task_repository_port.rb
│   │       └── user_repository_port.rb
│   ├── infrastructure/      # Adapters (Rails-specific)
│   │   └── adapters/
│   │       └── repositories/
│   │           ├── task_repository.rb
│   │           └── user_repository.rb
│   ├── controllers/         # Rails controllers (standard location)
│   │   └── api/
│   │       └── v1/
│   │           ├── tasks_controller.rb
│   │           └── auth_controller.rb
│   └── models/              # ActiveRecord models (standard location)
│       ├── user.rb
│       └── task.rb
├── config/
├── db/
│   ├── migrations/
│   └── seeds.rb
├── spec/
│   ├── domain/
│   ├── application/
│   ├── infrastructure/
│   ├── models/
│   ├── controllers/
│   └── requests/
├── Dockerfile
├── docker-compose.yml
└── README.md
```

## Implementation Steps

### 1. Project Setup

- Initialize Rails API-only app in `gen-ai/` folder
- Configure PostgreSQL database
- Set up Dockerfile and docker-compose.yml
- Configure environment variables

### 2. Dependencies (Gemfile)

- Core: `rails`, `pg`, `puma`
- Authentication: `devise_token_auth`
- Testing: `rspec-rails`, `factory_bot_rails`, `faker`, `simplecov`
- Documentation: `rswag`, `rswag-api`, `rswag-ui`
- Code Quality: `rubocop`, `rubocop-rails`, `rubocop-rspec`
- Utilities: `bcrypt`, `rack-cors`

### 3. Domain Layer (Core Business Logic)

- **Entities**: `User`, `Task` (plain Ruby objects)
- **Value Objects**: Task status enum (todo, doing, done)
- Business rules and validations at domain level

### 4. Application Layer (Use Cases)

- **Use Cases**:
  - `CreateTask`: Create new task for authenticated user
  - `UpdateTask`: Update existing task (with ownership validation)
  - `DeleteTask`: Delete task (with ownership validation)
  - `ListTasks`: List user's tasks with filtering
  - `AuthenticateUser`: Handle user login
- **Ports**: Define repository interfaces

### 5. Infrastructure Layer (Adapters)

- **Repositories**: Implement domain ports using ActiveRecord
  - `TaskRepository`: Implements `TaskRepositoryPort`
  - `UserRepository`: Implements `UserRepositoryPort`
- **Controllers**: RESTful API endpoints (in `app/controllers/` - Rails standard)
  - `Api::V1::TasksController`: CRUD operations
  - `Api::V1::AuthController`: Authentication endpoints
- **Persistence Models**: ActiveRecord models in `app/models/` (Rails standard location)
  - Models are thin, containing only persistence concerns
  - Task model uses enum with string values stored in database

### 6. Database Schema

- **Users table**: id, name, email, encrypted_password, created_at, updated_at
- **Tasks table**: id, title, description, status (string type), due_date, user_id, created_at, updated_at
- Status column is string type (not integer) to store enum values as strings: 'todo', 'doing', 'done'
- Add indexes for performance (user_id, status)

### 7. Authentication

- Configure Devise Token Auth
- Protect task endpoints with authentication
- Add before_action filters to validate authentication

### 8. API Endpoints (Versioned: /api/v1)

- `POST /api/v1/auth/sign_in` - User login
- `POST /api/v1/auth/sign_up` - User registration
- `GET /api/v1/tasks` - List user's tasks
- `POST /api/v1/tasks` - Create task
- `GET /api/v1/tasks/:id` - Show task
- `PUT /api/v1/tasks/:id` - Update task
- `DELETE /api/v1/tasks/:id` - Delete task

### 9. Validations

- **User**: name (presence), email (presence, uniqueness, format), password (presence, minimum length)
- **Task**: title (presence), description (optional), status (presence, enum with string values: todo, doing, done), due_date (presence, date validation)
- **Task Status Enum**: Configured to store string values in database using Rails enum with explicit string mapping (e.g., `enum status: { todo: 'todo', doing: 'doing', done: 'done' }`)

### 10. Testing Strategy

- **Domain specs**: Test entities and value objects
- **Application specs**: Test use cases (success, failure, edge cases)
- **Infrastructure specs**: Test repositories and controllers
- **Request specs**: Integration tests for API endpoints
- **Factory Bot**: Create factories for User and Task
- **Coverage**: Configure SimpleCov (target: > 80% acceptable)

### 11. Swagger Documentation

- Configure rswag
- Document all API endpoints
- Include request/response examples
- Generate Swagger JSON

### 12. Code Quality

- Configure Rubocop with Rails and RSpec extensions
- Create `.rubocop.yml` with appropriate rules
- Ensure all code passes Rubocop checks

### 13. Seeds

- Create Harry Potter universe users (Harry, Hermione, Ron, etc.)
- Create related tasks for each user
- Use realistic task data

### 14. README.md

Include sections:

- Application overview
- Architecture diagram and explanation
- Setup instructions (Docker and local)
- Running the application
- Testing instructions
- API documentation link
- **Gen AI Prompt**: Copy of initial instructions
- **Gen AI Output**: Summary of generated code structure
- **Gen AI Process**: Methodology used

### 15. Docker Configuration

- Multi-stage Dockerfile for optimization
- docker-compose.yml with web and db services
- Environment variable configuration
- Volume mounts for development

## Key Files to Create/Modify

### Core Files

- `gen-ai/Gemfile` - Dependencies
- `gen-ai/Dockerfile` - Container definition
- `gen-ai/docker-compose.yml` - Multi-service setup
- `gen-ai/.rubocop.yml` - Linting rules
- `gen-ai/config/database.yml` - Database config
- `gen-ai/config/routes.rb` - API routes
- `gen-ai/db/seeds.rb` - Harry Potter seed data

### Domain Layer

- `app/domain/entities/user.rb`
- `app/domain/entities/task.rb`
- `app/domain/value_objects/task_status.rb`

### Application Layer

- `app/application/ports/task_repository_port.rb`
- `app/application/ports/user_repository_port.rb`
- `app/application/use_cases/tasks/create_task.rb`
- `app/application/use_cases/tasks/update_task.rb`
- `app/application/use_cases/tasks/delete_task.rb`
- `app/application/use_cases/tasks/list_tasks.rb`
- `app/application/use_cases/users/authenticate_user.rb`

### Infrastructure Layer

- `app/infrastructure/adapters/repositories/task_repository.rb`
- `app/infrastructure/adapters/repositories/user_repository.rb`

### Models (Rails Standard Location)

- `app/models/user.rb` (ActiveRecord model)
- `app/models/task.rb` (ActiveRecord model with enum storing string values)

### Controllers (Rails Standard Location)

- `app/controllers/api/v1/tasks_controller.rb`
- `app/controllers/api/v1/auth_controller.rb`

### Tests

- Spec files mirroring the structure above
- `spec/spec_helper.rb` - SimpleCov configuration
- `spec/rails_helper.rb` - RSpec Rails configuration
- `spec/factories/users.rb`
- `spec/factories/tasks.rb`
- `spec/models/user_spec.rb`
- `spec/models/task_spec.rb`
- `spec/controllers/api/v1/tasks_controller_spec.rb`
- `spec/controllers/api/v1/auth_controller_spec.rb`

## Testing Coverage Areas

- Domain entities validation
- Use cases: success, failure, edge cases
- Repository implementations
- Controller actions: authentication, authorization, CRUD
- API request/response formats
- Error handling
- Enum string storage validation

## Clean Code Principles Applied

- Single Responsibility Principle
- Dependency Inversion (ports and adapters)
- Separation of concerns (domain, application, infrastructure)
- DRY (Don't Repeat Yourself)
- Meaningful naming conventions
- Small, focused classes and methods

## Important Notes

### Rails Conventions

- Controllers are placed in `app/controllers/` following Rails conventions
- Models are placed in `app/models/` following Rails conventions
- Hexagonal Architecture layers (domain, application, infrastructure) coexist with Rails MVC structure

### Enum Configuration

- Task status enum must be explicitly configured to store string values in the database
- Use Rails enum syntax: `enum status: { todo: 'todo', doing: 'doing', done: 'done' }`
- Migration should create status column as string type, not integer
- This ensures long-term maintainability and readability of database records