# Technical Exercise – Library

This repository contains my technical exercise for Ruby on Rails Software Engineer role.  
It is structured into three main modules, each one focused on a specific part of the technical test.

---

## Project Structure

```
.
├── backend/
├── frontend/
└── gen-ai/
```

---

### **1. `backend/`**
The [backend](backend/) folder contains a **Ruby on Rails REST API** for a Library Management System. This implementation is based on the User Story created through the assigment requirements.    
The API exposes the key features for managing library resources and will be consumed by the frontend application.   
Readme: [backend/README.md](backend/README.md)   
User Story: [user-story.md](user-story.md)


### Technical Decisions

Below are the main technical decisions made during the development of this backend exercise, along with the reasoning behind each one.

#### **Database Choice — PostgreSQL**
PostgreSQL was selected after evaluating the CAP theorem and understanding that this application requires reasonable freshness of data while prioritizing **consistency** and **availability** over partition tolerance. A relational database provides ACID guarantees, complex querying capabilities, and strong reliability.

#### **Horizontal Scalability**
The application is prepared for horizontal scaling and optimized to take advantage of machine resources. Even though relational databases require more structured planning for horizontal scaling, the service layer is fully ready for this approach. Future strategies may include replicas, sharding, or partitioning if necessary.

#### **Clean Architecture**
Clean Architecture was chosen because the system appeared too complex to be implemented solely with a traditional MVC structure, especially considering future evolution and maintainability. At the same time, it was not complex or domain-rich enough to justify a full Hexagonal Architecture (Ports and Adapters) approach. Clean Architecture offers a balanced middle ground: it improves separation of concerns, keeps business rules decoupled from frameworks, and provides a scalable foundation without unnecessary structural overhead.

#### **Caching with Redis**
Redis is used to reduce database load for endpoints that do not require constant access. Caching strategies vary depending on the nature of the endpoint—for example, book listings and authenticated session validations. This reduces latency and improves system performance.

#### **Background Jobs — Sidekiq**
Sidekiq was chosen for background job processing due to its simplicity, robustness, and strong adoption within the Ruby ecosystem. At the moment, it is used for sending password-recovery emails, but it also serves as a foundation for future asynchronous tasks, such as notifying users about overdue borrowings or performing scheduled maintenance operations. Sidekiq is generally more efficient and widely supported compared to alternatives like Resque, making it a reliable long-term choice.

#### **Internationalization (i18n)**
The project includes a basic i18n structure to support future multilingual environments. All user-facing messages should be added to the translation files, keeping the codebase organized and ready for expansion.

#### **Observability — Sentry**
Sentry was chosen for observability because it provides more advanced features compared to Airbrake. If the system scales substantially, tools like **New Relic** or **Datadog** can be introduced for deeper observability, distributed tracing, and APM capabilities.

#### **Data Structure for Books**
The `books` table stores:
- Total number of copies  
- Number of loaned copies  

This is a simpler and more performant model for the current requirements. If individual book units need to be tracked in the future (e.g., conditions, metadata, unique identifiers), the system can evolve to include a `book_units` table.

#### **Database Search Optimization — GIN Indexes**
To optimize book search queries, I added GIN indexes covering the three searchable fields: author, genre, and title. This approach is significantly more efficient than relying on unindexed fields, while avoiding the complexity of adding a full external search engine at this stage.
If the system grows and requires more advanced search capabilities (ranking, fuzzy search, synonyms), we can evolve toward a dedicated tool such as Elasticsearch.
Additionally, the current structure stores the genre directly in the books table; in the future, this can evolve into a dedicated "genres" entity if the domain requires richer metadata or relationships.

#### **User Role Enum**
User roles are stored as integers instead of strings. This improves performance and reduces storage usage. While it makes database queries slightly less human-readable, the trade-off is acceptable given the expected scale in user count.

#### **Password Recovery Flow**
A simple recovery mechanism was implemented using a six-digit token sent to the user's email. The user can reset their password using this token. This keeps the implementation straightforward while meeting necessary security requirements.

#### **Dashboard Architecture**
The dashboard endpoint was intentionally designed to be lightweight and scalable. It provides summarized data for librarians while the `borrowings` endpoint offers filtered data (e.g., overdue books or user-specific loans).  
Splitting endpoints keeps payloads smaller, improves pagination control, avoids duplication, and simplifies backend maintenance.

#### **Pagination Strategy**
Offset/limit pagination was chosen to simplify frontend development and give users better navigational control. Given the domain (library system) and expected volume of data, this approach is sufficiently scalable and user-friendly.

---

### **2. `frontend/`**
The [frontend](frontend/) folder contains a **React web application** for the Library Management System.  
It connects to the backend API created in this project and allows interaction through a simple, clean UI.   
This application is focused on demonstrating full-stack integration and a functional workflow between frontend and backend.   
Readme: [frontend/README.md](frontend/README.md)   
User Story: [user-story.md](user-story.md)
![Frontend Demo](frontend.gif)



### Technical Decisions
Below are the main frontend decisions made for this project and the reasoning behind each one.

#### **Folder Architecture — Feature-Based**
The project uses a **feature-based folder structure** instead of a traditional layer-based one (components/pages/hooks). Grouping files by domain (e.g. `books`, `borrowings`, `auth`) makes the codebase easier to scale, reduces coupling between modules, and improves maintainability.  
Atomic Design was considered but would introduce more complexity than needed for this context. The application has clearly defined domains but does not require a full-blown design system. The feature-based approach strikes a good balance between scalability, simplicity, and alignment with Clean Architecture and DDD concepts.

#### **State Management — TanStack Query + Context API**
State management is split between **TanStack Query** and **React Context API**:
- **TanStack Query** manages **server state**, such as books, borrowings, and dashboard data. It provides caching, background refetching, and automatic synchronization with the backend.
- **Context API** is used for **local UI state**, such as filters, view modes, or UI toggles that do not need to be persisted on the server.
This approach keeps the architecture simple while taking advantage of the fact that most of the relevant state comes from the backend. If the frontend becomes more complex in the future and requires richer client-side state, we can evolve to a dedicated state management solution like **Zustand** without breaking the current design.

#### **Styling — Tailwind CSS**
Styling is implemented with **Tailwind CSS** instead of Styled Components or CSS Modules. Tailwind was chosen because it:
- Simplifies the definition of colors, spacing, and layout.
- Encourages consistency through utility classes.
- Reduces boilerplate when building UI components.
- Speeds up development by allowing quick visual iterations directly in JSX.

For the current scope, Tailwind provides a lightweight and scalable styling strategy, while still allowing us to build more abstract UI components on top of it if the design system evolves.

#### **Internationalization (i18n)**
The frontend includes a basic **i18n setup** to support internationalization. All user-facing text is expected to be moved into translation files, instead of being hardcoded in components. This keeps the application ready for multiple languages and aligned with the backend i18n strategy.

---

### **3. `gen-ai/`**
The [gen-ai](gen-ai/) folder contains the code that was generated by an AI assistant to build a **task-management CRUD system from scratch**.

- **Prompt:** The exact instruction provided to the AI.
- **Plan:** The architecture + step-by-step breakdown that the AI produced before coding. ([gen-ai-plan.md](gen-ai-plan.md))
- **Generated Code:** The resulting raw implementation ([gen-ai/](gen-ai/)).
- **Conclusion**: 

```
---
PRE DEVELOPMENT INSTRUCTIONS
---
1. Build a simple Ruby on Rails Application (Api Only)
2. Use latest Ruby version and latest Rails version. Both of them must be stable and compatible with each other
3. This application must be dockerized
4. Use RSpec to test the application layers. It must handle success cases, failure cases and edge cases
5. Even the Ruby on Rails has MVC architecure, you need to apply Hexagonal Architecture (Ports and Adapters) as well
6. The db must be PostgreSQL
7. Check coverage with simplecov. It can't be lower than 80%
8. Create a readme to summarize what is the application, to tell how to run and how to test this application. Add a section to show the architecture of application.
9. This readme must have more three sections: Gen AI Prompt; Gen AI Output; Gen AI Process
10. Search and apply Ruby on Rails good pratices rules to improve your performance and accuracy building this application
11. Once everything is done, generate a swagger
12. Apply Clean Code and Clean Architecture concepts. 
13. Use rubocop as a linter
14. Make sure that application is running, that tests passed and that rubocop is without errors
15. Add the validations to elements
16. Create some seed users and tasks related do Harry Potter's universe
17. Make the plan in english
18. Create this application inside gen-ai folder
---
REQUIREMENTS
---
1. build a simple task management system
2. The system should support the following functionality:
- Create, read, update, and delete tasks (CRUD)
- Each task has a title, description, status, and due_date
- Tasks are associated with a user
3. User must be authenticated to manage the tasks
4. Each user has name, email and password
```

#### **Plan**

After running the prompt in Plan mode, Cursor generated a step-by-step plan to build the application.
During the review of this initial plan, I identified a few issues and opportunities for improvement, such as:
- Controllers and models being placed outside the usual framework folder structure.
- The task status enum was modeled to store values as integers rather than strings, which may cause confusion when inspecting the database.
- Other small architectural and structural details that could be improved.

I requested adjustments to the plan to fix these points.
The updated version of the plan, after these refinements, is stored in the file [gen-ai-plan.md](gen-ai-plan.md).

With the improved plan ready, I asked Cursor’s Agent mode to build the implementation based on the final plan.

Agent mode then created the necessary files and code for:
- The task management models, controllers, and routes.
- Supporting configuration (e.g. Docker setup, database, tests).
- The basic CRUD operations for the task management system.

***Pre-Accept Review***

Before accepting the changes proposed by the Agent, I followed my usual review flow:
- Run the application (or bring up the environment, e.g. via Docker).
- Test the functionality manually to ensure the core features behave as expected.
- Run the automated tests (e.g. RSpec).
- Review the code to check structure, style, and consistency.

During this phase, several issues surfaced, such as:
- Docker failing to start due to library conflicts and pending or broken migrations.
- RSpec tests failing.
- Rubocop reporting multiple offenses (style, formatting, or minor code smells).

I fixed all these problems, adjusted the configuration where needed, and performed a light code review to ensure everything was in a stable state.

After that, I accepted the changes.

***Post-Accept Deep Review***

Once the changes were accepted, I carried out a deeper review of the codebase.
This second pass is important to catch issues that are not always visible in the first round, such as:
- Architectural misalignments.
- Violations of patterns or conventions used in the project.
- Subtle problems in business logic that might not break tests immediately but could cause issues later.
- Check test coverage.
- This deeper review covered both production code and test code.

***Importance of Verifying AI-Generated Code***

Both the application code and the test suite must be carefully reviewed when using AI-generated code.
Even when the tests are passing and the application seems to run correctly, there can still be:
- Hidden edge cases.
- Incorrect assumptions in the business rules.
- Design decisions that may be costly to fix later.

Most part of the errors could be avoided in the next time with rules and improvements to the prompt.
Because of that, I treat AI as a powerful assistant, not as an infallible source of truth.
Thorough validation at this stage is crucial to avoid introducing expensive bugs or architectural problems into the codebase.
