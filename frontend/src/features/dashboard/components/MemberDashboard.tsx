import { Link } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { ROUTES, PAGINATION } from '@shared/constants';
import { Card, CardTitle, Button, Spinner, EmptyState } from '@shared/components/ui';
import { useBorrowings } from '@features/borrowings/hooks/useBorrowings';
import { BorrowingCard } from '@features/borrowings/components/BorrowingCard';

export function MemberDashboard() {
  const { t } = useTranslation();

  const { data, isLoading } = useBorrowings({
    status: 'active',
    page: 1,
    per_page: PAGINATION.DEFAULT_PER_PAGE,
  });

  return (
    <div className="space-y-8">
      <Card variant="elevated">
        <div className="flex items-center justify-between mb-6">
          <CardTitle>{t('dashboard.memberDashboard')}</CardTitle>
          <Link to={ROUTES.BORROWINGS}>
            <Button variant="secondary" size="sm">
              {t('borrowings.allBorrowings')}
            </Button>
          </Link>
        </div>

        {isLoading ? (
          <div className="flex justify-center py-12">
            <Spinner />
          </div>
        ) : !data?.data.length ? (
          <EmptyState
            icon={
              <svg className="w-16 h-16" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={1.5}
                  d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"
                />
              </svg>
            }
            title={t('dashboard.noBorrowings')}
            action={
              <Link to={ROUTES.BOOKS}>
                <Button>{t('navigation.books')}</Button>
              </Link>
            }
          />
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
            {data.data.slice(0, 6).map((borrowing) => (
              <BorrowingCard key={borrowing.id} borrowing={borrowing} />
            ))}
          </div>
        )}
      </Card>
    </div>
  );
}

