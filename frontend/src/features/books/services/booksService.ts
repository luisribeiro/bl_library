import { api } from '@config/api';
import type { Book, BookFilters, BookFormData, PaginatedResponse, Pagination } from '@shared/types';

interface BooksApiResponse {
  data: Book[];
  meta?: {
    total: number;
    page: number;
    per_page: number;
    total_pages: number;
  };
  pagination?: Pagination;
}

export const booksService = {
  getBooks: async (filters?: BookFilters): Promise<PaginatedResponse<Book>> => {
    const params = new URLSearchParams();
    if (filters?.q) params.append('q', filters.q);
    if (filters?.page) params.append('page', filters.page.toString());
    if (filters?.per_page) params.append('per_page', filters.per_page.toString());

    const response = await api.get<BooksApiResponse>(`/books?${params.toString()}`);
    const responseData = response.data;

    if (responseData.pagination) {
      return {
        data: responseData.data,
        pagination: responseData.pagination,
      };
    }

    if (responseData.meta) {
      return {
        data: responseData.data,
        pagination: {
          current_page: responseData.meta.page,
          total_pages: responseData.meta.total_pages,
          total_count: responseData.meta.total,
          per_page: responseData.meta.per_page,
        },
      };
    }

    const perPage = filters?.per_page || 3;
    const currentPage = filters?.page || 1;
    const returnedCount = responseData.data.length;
    
    const totalPages = returnedCount < perPage 
      ? currentPage 
      : Math.max(currentPage, Math.ceil(returnedCount / perPage));

    return {
      data: responseData.data,
      pagination: {
        current_page: currentPage,
        total_pages: totalPages,
        total_count: returnedCount,
        per_page: perPage,
      },
    };
  },

  getBook: async (id: number): Promise<Book> => {
    const response = await api.get<{ book?: Book; data?: Book } | Book>(`/books/${id}`);
    const responseData = response.data;
    if ('book' in responseData && responseData.book) {
      return responseData.book;
    }
    if ('data' in responseData && responseData.data) {
      return responseData.data;
    }
    return responseData as Book;
  },

  createBook: async (data: BookFormData): Promise<Book> => {
    const response = await api.post<Book>('/books', { book: data });
    return response.data;
  },

  updateBook: async (id: number, data: BookFormData): Promise<Book> => {
    const response = await api.put<Book>(`/books/${id}`, { book: data });
    return response.data;
  },

  deleteBook: async (id: number): Promise<void> => {
    await api.delete(`/books/${id}`);
  },
};

