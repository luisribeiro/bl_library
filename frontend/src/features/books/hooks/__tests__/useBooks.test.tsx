import { renderHook, waitFor } from '@testing-library/react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ReactNode } from 'react';
import { useBooks, useBook } from '../useBooks';
import { booksService } from '../../services/booksService';

jest.mock('../../services/booksService');

const mockedBooksService = booksService as jest.Mocked<typeof booksService>;

const createWrapper = () => {
  const queryClient = new QueryClient({
    defaultOptions: {
      queries: { retry: false },
    },
  });

  return function Wrapper({ children }: { children: ReactNode }) {
    return <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>;
  };
};

describe('useBooks', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('fetches books successfully', async () => {
    const mockBooks = {
      data: [
        {
          id: 1,
          title: 'Harry Potter',
          author: 'J.K. Rowling',
          genre: 'Fantasy',
          isbn: '123',
          total_copies: 5,
          available_copies: 3,
          created_at: '2024-01-01',
          updated_at: '2024-01-01',
        },
      ],
      pagination: {
        current_page: 1,
        total_pages: 1,
        total_count: 1,
        per_page: 10,
      },
    };

    mockedBooksService.getBooks.mockResolvedValue(mockBooks);

    const { result } = renderHook(() => useBooks(), {
      wrapper: createWrapper(),
    });

    await waitFor(() => {
      expect(result.current.isSuccess).toBe(true);
    });

    expect(result.current.data).toEqual(mockBooks);
  });

  it('handles errors', async () => {
    mockedBooksService.getBooks.mockRejectedValue(new Error('Network error'));

    const { result } = renderHook(() => useBooks(), {
      wrapper: createWrapper(),
    });

    await waitFor(() => {
      expect(result.current.isError).toBe(true);
    });
  });
});

describe('useBook', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('fetches a single book', async () => {
    const mockBook = {
      id: 1,
      title: 'Harry Potter',
      author: 'J.K. Rowling',
      genre: 'Fantasy',
      isbn: '123',
      total_copies: 5,
      available_copies: 3,
      created_at: '2024-01-01',
      updated_at: '2024-01-01',
    };

    mockedBooksService.getBook.mockResolvedValue(mockBook);

    const { result } = renderHook(() => useBook(1), {
      wrapper: createWrapper(),
    });

    await waitFor(() => {
      expect(result.current.isSuccess).toBe(true);
    });

    expect(result.current.data).toEqual(mockBook);
  });

  it('does not fetch when id is 0', () => {
    const { result } = renderHook(() => useBook(0), {
      wrapper: createWrapper(),
    });

    expect(result.current.isFetching).toBe(false);
    expect(mockedBooksService.getBook).not.toHaveBeenCalled();
  });
});

