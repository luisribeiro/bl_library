import { useBorrowings } from '@features/borrowings/hooks/useBorrowings';
import type { Borrowing, Pagination } from '@shared/types';

interface OverdueBorrowingsResponse {
  data: Borrowing[];
  meta?: {
    total: number;
    page: number;
    per_page: number;
    total_pages: number;
  };
  pagination?: Pagination;
}

export function useOverdueMembers(page: number = 1, perPage: number = 20) {
  const { data, isLoading, error } = useBorrowings({
    status: 'overdue',
    page,
    per_page: perPage,
  });

  let pagination: Pagination | undefined = undefined;

  if (data?.pagination) {
    pagination = data.pagination;
  } else {
    const response = data as unknown as OverdueBorrowingsResponse;
    if (response?.meta) {
      pagination = {
        current_page: response.meta.page,
        total_pages: response.meta.total_pages,
        total_count: response.meta.total,
        per_page: response.meta.per_page,
      };
    }
  }

  return {
    overdueBorrowings: data?.data || [],
    pagination,
    isLoading,
    error,
  };
}

