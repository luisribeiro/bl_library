import { useState } from 'react';
import { Link } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { useAuth } from '@shared/contexts/AuthContext';
import { ROUTES, PAGINATION } from '@shared/constants';
import { Button, Spinner, EmptyState, Pagination, Alert } from '@shared/components/ui';
import { useBooks } from '../hooks/useBooks';
import { useBorrowBook } from '@features/borrowings/hooks/useBorrowings';
import { BookCard } from '../components/BookCard';
import { BookFilters } from '../components/BookFilters';
import type { BookFilters as BookFiltersType, Book } from '@shared/types';
import { getErrorMessage } from '@config/api';

export function BooksPage() {
  const { t } = useTranslation();
  const { user } = useAuth();
  const [filters, setFilters] = useState<BookFiltersType>({
    page: PAGINATION.DEFAULT_PAGE,
    per_page: PAGINATION.DEFAULT_PER_PAGE,
  });
  const [borrowingBookId, setBorrowingBookId] = useState<number | null>(null);
  const [borrowError, setBorrowError] = useState<string | null>(null);
  const [borrowSuccess, setBorrowSuccess] = useState<string | null>(null);

  const { data, isLoading, error } = useBooks(filters);
  const borrowMutation = useBorrowBook();

  const handleFilter = (newFilters: BookFiltersType) => {
    setFilters((prev) => ({
      ...newFilters,
      page: 1,
      per_page: prev.per_page || PAGINATION.DEFAULT_PER_PAGE,
    }));
  };

  const handlePageChange = (page: number) => {
    setFilters((prev) => ({
      ...prev,
      page,
      per_page: prev.per_page || PAGINATION.DEFAULT_PER_PAGE,
    }));
  };

  const handleBorrow = async (book: Book) => {
    try {
      setBorrowingBookId(book.id);
      setBorrowError(null);
      setBorrowSuccess(null);
      await borrowMutation.mutateAsync(book.id);
      setBorrowSuccess(t('books.borrowSuccess'));
    } catch (err) {
      setBorrowError(getErrorMessage(err));
    } finally {
      setBorrowingBookId(null);
    }
  };

  if (error) {
    return (
      <div className="text-center py-12">
        <Alert variant="error">{getErrorMessage(error)}</Alert>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <h1 className="text-3xl font-display font-bold text-hg-gold">{t('books.title')}</h1>
        {user?.role === 'librarian' && (
          <Link to={ROUTES.BOOK_NEW}>
            <Button>
              <svg className="w-4 h-4 mr-2" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M12 4v16m8-8H4"
                />
              </svg>
              {t('books.addBook')}
            </Button>
          </Link>
        )}
      </div>

      {borrowError && (
        <Alert variant="error" onClose={() => setBorrowError(null)}>
          {borrowError}
        </Alert>
      )}

      {borrowSuccess && (
        <Alert variant="success" onClose={() => setBorrowSuccess(null)}>
          {borrowSuccess}
        </Alert>
      )}

      <BookFilters onFilter={handleFilter} initialFilters={filters} />

      {isLoading ? (
        <div className="flex justify-center py-12">
          <Spinner size="lg" />
        </div>
      ) : !data?.data.length ? (
        <EmptyState
          icon={
            <svg className="w-16 h-16" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={1}
                d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"
              />
            </svg>
          }
          title={t('books.noBooks')}
          description={t('common.noResults')}
        />
      ) : (
        <>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
            {data.data.map((book) => (
              <BookCard
                key={book.id}
                book={book}
                onBorrow={handleBorrow}
                isBorrowing={borrowingBookId === book.id}
              />
            ))}
          </div>

          {data.pagination && data.pagination.total_pages > 1 && (
            <div className="mt-6">
              <Pagination
                currentPage={data.pagination.current_page}
                totalPages={data.pagination.total_pages}
                onPageChange={handlePageChange}
              />
            </div>
          )}
        </>
      )}
    </div>
  );
}

