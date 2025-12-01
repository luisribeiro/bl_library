import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { QUERY_KEYS } from '@shared/constants';
import { booksService } from '../services/booksService';
import type { BookFilters, BookFormData } from '@shared/types';

export function useBooks(filters?: BookFilters) {
  return useQuery({
    queryKey: [
      QUERY_KEYS.BOOKS,
      filters?.q,
      filters?.page,
      filters?.per_page,
    ],
    queryFn: () => booksService.getBooks(filters),
  });
}

export function useBook(id: number) {
  return useQuery({
    queryKey: [QUERY_KEYS.BOOK, id],
    queryFn: () => booksService.getBook(id),
    enabled: !!id,
  });
}

export function useCreateBook() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: BookFormData) => booksService.createBook(data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.BOOKS] });
    },
  });
}

export function useUpdateBook() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: number; data: BookFormData }) =>
      booksService.updateBook(id, data),
    onSuccess: (_, { id }) => {
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.BOOKS] });
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.BOOK, id] });
    },
  });
}

export function useDeleteBook() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (id: number) => booksService.deleteBook(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.BOOKS] });
    },
  });
}

