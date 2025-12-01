import { api } from '@config/api';
import type { Borrowing, PaginatedResponse } from '@shared/types';

interface BorrowingsFilters {
  status?: 'active' | 'returned' | 'overdue';
  page?: number;
  per_page?: number;
}

interface BorrowingsApiResponse {
  data: Borrowing[];
  meta?: {
    total: number;
    page: number;
    per_page: number;
    total_pages: number;
  };
  pagination?: PaginatedResponse<Borrowing>['pagination'];
}

export const borrowingsService = {
  getBorrowings: async (filters?: BorrowingsFilters): Promise<PaginatedResponse<Borrowing>> => {
    const params = new URLSearchParams();
    if (filters?.status) params.append('status', filters.status);
    if (filters?.page) params.append('page', filters.page.toString());
    if (filters?.per_page) params.append('per_page', filters.per_page.toString());

    const response = await api.get<BorrowingsApiResponse>(`/borrowings?${params.toString()}`);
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

    return {
      data: responseData.data,
      pagination: {
        current_page: 1,
        total_pages: 1,
        total_count: responseData.data.length,
        per_page: filters?.per_page || 20,
      },
    };
  },

  borrowBook: async (bookId: number): Promise<Borrowing> => {
    const response = await api.post<Borrowing>('/borrowings', { book_id: bookId });
    return response.data;
  },

  returnBook: async (borrowingId: number): Promise<Borrowing> => {
    const response = await api.patch<Borrowing>(`/borrowings/${borrowingId}/return`, {});
    return response.data;
  },
};

