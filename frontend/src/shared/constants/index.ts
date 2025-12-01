export const API_BASE_URL = '/api/v1';

export const ROUTES = {
  HOME: '/',
  LOGIN: '/login',
  SIGNUP: '/signup',
  FORGOT_PASSWORD: '/forgot-password',
  RESET_PASSWORD: '/reset-password',
  DASHBOARD: '/dashboard',
  BOOKS: '/books',
  BOOK_DETAILS: '/books/:id',
  BOOK_NEW: '/books/new',
  BOOK_EDIT: '/books/:id/edit',
  BORROWINGS: '/borrowings',
  MEMBERS: '/members',
  MEMBER_DETAILS: '/members/:id',
} as const;

export const ROLES = {
  MEMBER: 'member',
  LIBRARIAN: 'librarian',
} as const;

export const STORAGE_KEYS = {
  AUTH_TOKEN: 'auth_token',
  USER: 'user',
  LANGUAGE: 'language',
} as const;

export const QUERY_KEYS = {
  USER: 'user',
  BOOKS: 'books',
  BOOK: 'book',
  BORROWINGS: 'borrowings',
  DASHBOARD: 'dashboard',
  MEMBERS: 'members',
} as const;

export const PAGINATION = {
  DEFAULT_PAGE: 1,
  DEFAULT_PER_PAGE: 10,
} as const;

export const BORROWING_PERIOD_DAYS = 14;

