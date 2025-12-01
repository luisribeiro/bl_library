# Library - Frontend

A modern React frontend for the Library Management System. This application allows library members to browse and borrow books, while librarians can manage the entire library catalog and user base.

## Tech Stack

- **Framework:** React 18 + TypeScript
- **Build Tool:** Vite
- **Routing:** React Router v6
- **State Management:** TanStack Query + Context API
- **Forms:** React Hook Form + Zod
- **HTTP Client:** Axios
- **Styling:** Tailwind CSS
- **i18n:** react-i18next
- **Testing:** Jest + React Testing Library
- **Linting:** ESLint + Prettier

## Prerequisites

- Node.js 20+
- npm 10+
- Backend API running on `http://localhost:3001`

## Getting Started

### Installation

```bash
# Install dependencies
npm install
```

### Development

```bash
# Start development server
npm run dev
```

The application will be available at `http://localhost:3000`.

### Building for Production

```bash
# Build the application
npm run build

# Preview production build
npm run preview
```

## Available Scripts

| Command | Description |
|---------|-------------|
| `npm run dev` | Start development server |
| `npm run build` | Build for production |
| `npm run preview` | Preview production build |
| `npm run lint` | Run ESLint |
| `npm run lint:fix` | Run ESLint with auto-fix |
| `npm run format` | Format code with Prettier |
| `npm run test` | Run tests |
| `npm run test:watch` | Run tests in watch mode |
| `npm run test:coverage` | Run tests with coverage |

## Project Structure

```
src/
├── features/           # Feature-based modules
│   ├── auth/          # Authentication (login, signup, password reset)
│   ├── books/         # Book management (CRUD, search)
│   ├── borrowings/    # Borrowing management
│   ├── dashboard/     # Dashboards (member & librarian)
│   └── members/       # Member management (librarian only)
├── shared/            # Shared code
│   ├── components/    # Reusable UI components
│   ├── contexts/      # React contexts
│   ├── hooks/         # Shared hooks
│   ├── types/         # TypeScript types
│   ├── utils/         # Utility functions
│   └── constants/     # Constants and configuration
├── config/            # App configuration
│   ├── api.ts         # Axios instance and interceptors
│   ├── queryClient.ts # TanStack Query configuration
│   └── routes.tsx     # Route definitions
├── i18n/              # Internationalization
│   ├── config.ts      # i18n configuration
│   └── locales/       # Translation files
└── styles/            # Global styles
```

## Features

### Authentication
- User login and registration
- Password reset via email token
- JWT token management
- Role-based access control (Member/Librarian)

### Member Features
- Browse available books
- Search and filter books by title, author, genre
- Borrow available books
- View borrowing history and due dates
- Dashboard with active borrowings

### Librarian Features
- All member features
- Create, edit, and delete books
- Process book returns
- View library statistics
- Manage members and promote to librarian
- View overdue borrowings and members

## Docker

### Development

```bash
# Build and run development container
docker-compose up --build
```

```bash
# Build and run locally
npm run dev
```

## Environment Variables

The application uses Vite's proxy configuration for development. For production, configure the nginx proxy to point to your backend API.

## Testing

```bash
# Run all tests
npm run test

# Run tests in watch mode
npm run test:watch

# Generate coverage report
npm run test:coverage
```

## Linting & Formatting

```bash
# Check for linting errors
npm run lint

# Fix linting errors
npm run lint:fix

# Format code
npm run format
```

## Theming

The application uses a Hogwarts-inspired theme with:

- **Colors:** Gold, burgundy, dark backgrounds
- **Typography:** Cinzel (display), Crimson Text (body)
- **House colors:** Gryffindor, Slytherin, Ravenclaw, Hufflepuff

Custom Tailwind classes are available:
- `text-hg-gold`
- `bg-hg-dark`
- `border-hg-burgundy`
- etc.

## Contributing

1. Follow the coding standards in `.cursor/rules/`
2. Write tests for new features
3. Ensure all tests pass before committing
4. Run linter and formatter before committing

## License

MIT
