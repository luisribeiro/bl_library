import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Card, CardTitle, Spinner, EmptyState } from '@shared/components/ui';
import { useDashboard } from '../hooks/useDashboard';
import { useOverdueMembers } from '../hooks/useOverdueMembers';
import { StatsCard } from './StatsCard';
import { formatDate } from '@shared/utils';
import { getErrorMessage } from '@config/api';
import { Alert } from '@shared/components/ui';

export function LibrarianDashboard() {
  const { t } = useTranslation();
  const { data, isLoading, error } = useDashboard();
  const [overduePage, setOverduePage] = useState(1);
  const { overdueBorrowings, pagination, isLoading: isLoadingOverdue, error: overdueError } = useOverdueMembers(
    overduePage,
    20
  );

  if (isLoading) {
    return (
      <div className="flex justify-center py-12">
        <Spinner size="lg" />
      </div>
    );
  }

  if (error) {
    return <Alert variant="error">{getErrorMessage(error)}</Alert>;
  }

  if (!data) return null;

  return (
    <div className="space-y-8">
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
        <StatsCard
          title={t('dashboard.totalBooks')}
          value={data.total_books}
          icon={
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"
              />
            </svg>
          }
        />

        <StatsCard
          title={t('dashboard.totalBorrowed')}
          value={data.total_borrowed}
          icon={
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"
              />
            </svg>
          }
        />

        <StatsCard
          title={t('dashboard.dueToday')}
          value={data.due_today}
          variant={data.due_today > 0 ? 'warning' : 'default'}
          icon={
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"
              />
            </svg>
          }
        />

        <StatsCard
          title={t('dashboard.overdueMembers')}
          value={data.overdue_count}
          variant={data.overdue_count > 0 ? 'danger' : 'default'}
          icon={
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"
              />
            </svg>
          }
        />
      </div>

      <div>
        <CardTitle className="mb-6">{t('dashboard.overdueMembers')}</CardTitle>

        {isLoadingOverdue ? (
          <div className="flex justify-center py-12">
            <Spinner size="lg" />
          </div>
        ) : overdueError ? (
          <Alert variant="error">{getErrorMessage(overdueError)}</Alert>
        ) : !overdueBorrowings?.length ? (
          <EmptyState
            icon={
              <svg className="w-16 h-16" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={1.5}
                  d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"
                />
              </svg>
            }
            title={t('dashboard.noOverdue')}
          />
        ) : (
          <>
            <div className="grid grid-cols-1 gap-4">
              {overdueBorrowings.map((borrowing) => (
                <Card key={borrowing.id} variant="elevated">
                  <div className="space-y-4">
                    {borrowing.user && (
                      <div>
                        <h3 className="text-xl font-semibold text-hg-gold">
                          {borrowing.user.name}
                        </h3>
                        <p className="text-sm text-hg-parchment/70 mt-1">
                          {borrowing.user.email}
                        </p>
                      </div>
                    )}
                    <div className="pt-2 border-t border-hg-gold/10">
                      <h4 className="text-base font-medium text-hg-parchment mb-1">
                        {borrowing.book_title || borrowing.book?.title}
                      </h4>
                      <p className="text-sm text-hg-parchment/70 mb-3">
                        {t('books.author')}: {borrowing.book_author || borrowing.book?.author}
                      </p>
                      <div className="text-sm">
                        <span className="text-hg-parchment/50">{t('borrowings.dueDate')}: </span>
                        <span className="text-hg-parchment/80">{formatDate(borrowing.due_date)}</span>
                      </div>
                    </div>
                  </div>
                </Card>
              ))}
            </div>
            {pagination && pagination.total_pages > 1 && (
              <div className="flex items-center justify-between mt-6 pt-6 border-t border-hg-gold/10">
                <p className="text-sm text-hg-parchment/70">
                  {t('common.showing')} {((overduePage - 1) * (pagination.per_page || 20)) + 1} - {Math.min(overduePage * (pagination.per_page || 20), pagination.total_count)} {t('common.of')} {pagination.total_count}
                </p>
                <div className="flex gap-2">
                  <button
                    onClick={() => setOverduePage((prev) => Math.max(1, prev - 1))}
                    disabled={overduePage === 1}
                    className="px-4 py-2 text-sm font-medium text-hg-parchment bg-hg-gold/10 rounded-md hover:bg-hg-gold/20 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
                  >
                    {t('common.previous')}
                  </button>
                  <button
                    onClick={() => setOverduePage((prev) => prev + 1)}
                    disabled={overduePage >= pagination.total_pages}
                    className="px-4 py-2 text-sm font-medium text-hg-parchment bg-hg-gold/10 rounded-md hover:bg-hg-gold/20 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
                  >
                    {t('common.next')}
                  </button>
                </div>
              </div>
            )}
          </>
        )}
      </div>
    </div>
  );
}

