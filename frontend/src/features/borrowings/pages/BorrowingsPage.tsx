import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { useAuth } from '@shared/contexts/AuthContext';
import { PAGINATION } from '@shared/constants';
import { Button, Spinner, EmptyState, Pagination, Alert } from '@shared/components/ui';
import { useBorrowings, useReturnBook } from '../hooks/useBorrowings';
import { BorrowingCard } from '../components/BorrowingCard';
import type { Borrowing } from '@shared/types';
import { getErrorMessage } from '@config/api';

type BorrowingStatus = 'active' | 'returned' | 'overdue' | undefined;

export function BorrowingsPage() {
  const { t } = useTranslation();
  const { user } = useAuth();
  const [status, setStatus] = useState<BorrowingStatus>(undefined);
  const [page, setPage] = useState(1);
  const [returningId, setReturningId] = useState<number | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);

  const { data, isLoading, error: fetchError } = useBorrowings({
    status,
    page,
    per_page: PAGINATION.DEFAULT_PER_PAGE,
  });

  const returnMutation = useReturnBook();

  const handleReturn = async (borrowing: Borrowing) => {
    try {
      setReturningId(borrowing.id);
      setError(null);
      await returnMutation.mutateAsync(borrowing.id);
      setSuccess(t('books.returnSuccess'));
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setReturningId(null);
    }
  };

  const statusOptions: { value: BorrowingStatus; label: string }[] = [
    { value: undefined, label: t('borrowings.allBorrowings') },
    { value: 'active', label: t('borrowings.active') },
    { value: 'returned', label: t('borrowings.returned') },
    { value: 'overdue', label: t('borrowings.overdue') },
  ];

  if (fetchError) {
    return (
      <div className="text-center py-12">
        <Alert variant="error">{getErrorMessage(fetchError)}</Alert>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <h1 className="text-3xl font-display font-bold text-hg-gold">
          {user?.role === 'librarian' ? t('borrowings.allBorrowings') : t('borrowings.myBorrowings')}
        </h1>
      </div>

      {error && (
        <Alert variant="error" onClose={() => setError(null)}>
          {error}
        </Alert>
      )}

      {success && (
        <Alert variant="success" onClose={() => setSuccess(null)}>
          {success}
        </Alert>
      )}

      <div className="flex gap-2 flex-wrap">
        {statusOptions.map((option) => (
          <Button
            key={option.value ?? 'all'}
            variant={status === option.value ? 'primary' : 'secondary'}
            size="sm"
            onClick={() => {
              setStatus(option.value);
              setPage(1);
            }}
          >
            {option.label}
          </Button>
        ))}
      </div>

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
                d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"
              />
            </svg>
          }
          title={t('borrowings.noBorrowings')}
          description={t('common.noResults')}
        />
      ) : (
        <>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
            {data.data.map((borrowing) => (
              <BorrowingCard
                key={borrowing.id}
                borrowing={borrowing}
                onReturn={handleReturn}
                isReturning={returningId === borrowing.id}
              />
            ))}
          </div>

          {data.pagination && (
            <Pagination
              currentPage={data.pagination.current_page}
              totalPages={data.pagination.total_pages}
              onPageChange={setPage}
            />
          )}
        </>
      )}
    </div>
  );
}

