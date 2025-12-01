export interface User {
  id: number;
  email: string;
  name: string;
  role: 'member' | 'librarian';
  created_at: string;
  updated_at: string;
}

export interface Book {
  id: number;
  title: string;
  author: string;
  genre: string;
  isbn: string;
  total_copies: number;
  available_copies: number;
  created_at: string;
  updated_at: string;
}

export interface Borrowing {
  id: number;
  user_id: number;
  book_id: number;
  borrowed_at: string;
  due_date: string;
  returned_at: string | null;
  book?: Book;
  user?: User;
  book_title?: string;
  book_author?: string;
}

export interface DashboardStats {
  total_books: number;
  total_borrowed: number;
  due_today: number;
  overdue_count: number;
}

export interface OverdueMember {
  user: User;
  overdue_borrowings: Borrowing[];
}

export interface Pagination {
  current_page: number;
  total_pages: number;
  total_count: number;
  per_page: number;
}

export interface PaginatedResponse<T> {
  data: T[];
  pagination: Pagination;
}

export interface ApiError {
  error: string;
  errors?: Record<string, string[]>;
}

export interface AuthResponse {
  token: string;
  user: User;
}

export interface LoginCredentials {
  email: string;
  password: string;
}

export interface SignupData {
  name: string;
  email: string;
  password: string;
  password_confirmation: string;
}

export interface BookFilters {
  q?: string;
  page?: number;
  per_page?: number;
}

export interface BookFormData {
  title: string;
  author: string;
  genre: string;
  isbn: string;
  total_copies: number;
}

