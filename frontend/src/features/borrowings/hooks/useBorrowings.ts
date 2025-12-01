import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { QUERY_KEYS } from '@shared/constants';
import { borrowingsService } from '../services/borrowingsService';

interface BorrowingsFilters {
  status?: 'active' | 'returned' | 'overdue';
  page?: number;
  per_page?: number;
}

export function useBorrowings(filters?: BorrowingsFilters) {
  return useQuery({
    queryKey: [QUERY_KEYS.BORROWINGS, filters],
    queryFn: () => borrowingsService.getBorrowings(filters),
  });
}

export function useBorrowBook() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (bookId: number) => borrowingsService.borrowBook(bookId),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.BORROWINGS] });
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.BOOKS] });
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.DASHBOARD] });
    },
  });
}

export function useReturnBook() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (borrowingId: number) => borrowingsService.returnBook(borrowingId),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.BORROWINGS] });
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.BOOKS] });
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.DASHBOARD] });
    },
  });
}

