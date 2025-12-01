# User Story

As a Library User, I want to access a complete library management system, so that I can authenticate myself, view books, borrow or return them according to my role, and manage the library efficiently.

As a Librarian, I want to manage books and track member activity, so that I can maintain the library’s catalog and ensure proper borrowing workflows.

## Acceptance Criteria
### 1. Authentication & Authorization

Given an unauthenticated user
When they register or log in
Then they should receive an authentication token (or session) and access screens accordingly.

Given a user with role Member
When accessing book management actions (create, update, delete)
Then access must be denied with proper 403 responses.

Given a user with role Librarian
When performing book CRUD operations
Then they should be allowed to complete the action successfully.

### 2. Book Management

Users should be able to search books by title, author, or genre.

Librarians must be able to add, edit, and delete books including fields:
- title
- author
- genre
- ISBN
- total copies

API must return proper status codes (200, 201, 400, 404, 422, 403).

### 3. Borrowing & Returning

Given a member user and an available book
When they borrow it
Then the system must:
- Record the borrowing date
- Set the due date (2 weeks later)
- Decrease available copies
- Prevent borrowing the same book twice

Given a librarian
When marking a book as returned
Then the book must be restored to available inventory and borrowing closed.

### 4. Dashboards

#### Librarian Dashboard
Should display:
- Total books
- Total borrowed books
- Books due today
- List of members with overdue books

##### Member Dashboard
Should display:
- List of books borrowed
- Due dates
- Overdue items

### 5. API Requirements
RESTful API with endpoints for:
- Authentication
- Books (CRUD)
- Borrowings (borrow, return)
- Proper JSON responses for success and errors
- Comprehensive RSpec test coverage:
  - Models
  - Controllers
  - Requests
  - Services (if applicable)
- Demo-purpose seeded data included.

### 6. Frontend Requirements
Must be implemented with a modern frontend framework (React, Vue, etc.).
Must consume the backend API and support:
- Login
- Book CRUD (restricted to librarians)
- Search books
- Borrow/return flow
- Role-based dashboard
- UI must be:
  - Responsive
  - Clean and structured
  - Easy to navigate
- Include README with setup instructions.

## Definition of Done (DOD)
- All acceptance criteria implemented.
- Backend implemented in Ruby on Rails with full REST API.
- Frontend integrated and functional with chosen framework.
- Authentication & role-based authorization in place.
- Full RSpec coverage for all major components (models, requests, controllers).
- Seeded demo data included (users, books, samples of borrowings).
- Performance considerations implemented, including:
  - Appropriate caching (e.g., book search results, dashboards, frequently accessed queries).
  - Efficient database indexing (ISBN, title, author, genre).
- Scalability foundation:
  - Stateless API ready for horizontal scaling
  - Pagination on lists (books, members, borrowings)
  - N+1 queries eliminated
- Observability:
  - Logs for key flows (auth, borrow, return)
  - Basic metrics (request timing, error rates)
- All automated tests passing (CI green).
- Code reviewed and approved.
- Documentation updated (README + API notes).
- Application runs cleanly with no Rubocop or linter offenses.