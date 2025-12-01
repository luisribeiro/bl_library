import { useTranslation } from 'react-i18next';
import { Link } from 'react-router-dom';
import type { Borrowing } from '@shared/types';
import { Card, Badge, Button } from '@shared/components/ui';
import { formatDate, isOverdue, getDaysUntilDue } from '@shared/utils';
import { useAuth } from '@shared/contexts/AuthContext';

interface BorrowingCardProps {
  borrowing: Borrowing;
  onReturn?: (borrowing: Borrowing) => void;
  isReturning?: boolean;
}

export function BorrowingCard({ borrowing, onReturn, isReturning }: BorrowingCardProps) {
  const { t } = useTranslation();
  const { user } = useAuth();

  const isActive = !borrowing.returned_at;
  const isBookOverdue = isActive && isOverdue(borrowing.due_date);
  const daysLeft = getDaysUntilDue(borrowing.due_date);

  const getStatusBadge = () => {
    if (!isActive) {
      return <Badge variant="default">{t('borrowings.returned')}</Badge>;
    }
    if (isBookOverdue) {
      return <Badge variant="danger">{t('borrowings.overdue')}</Badge>;
    }
    return <Badge variant="success">{t('borrowings.active')}</Badge>;
  };

  const getDueDateText = () => {
    if (!isActive) return null;
    if (daysLeft === 0) return t('borrowings.dueToday');
    if (daysLeft < 0) return t('borrowings.daysOverdue', { days: Math.abs(daysLeft) });
    return t('borrowings.daysLeft', { days: daysLeft });
  };

  const bookTitle = borrowing.book?.title || borrowing.book_title;
  const bookAuthor = borrowing.book?.author || borrowing.book_author;
  const bookId = borrowing.book?.id;

  return (
    <Card variant="magical" className="flex flex-col h-full">
      <div className="flex-1">
        <div className="flex items-start justify-between mb-3">
          {getStatusBadge()}
          {isActive && (
            <span
              className={`text-xs ${isBookOverdue ? 'text-red-400' : 'text-hg-parchment/50'}`}
            >
              {getDueDateText()}
            </span>
          )}
        </div>

        {bookTitle && (
          <>
            {bookId ? (
              <Link to={`/books/${bookId}`}>
                <h3 className="text-lg font-display font-semibold text-hg-gold hover:text-hg-gold-light transition-colors mb-1">
                  {bookTitle}
                </h3>
              </Link>
            ) : (
              <h3 className="text-lg font-display font-semibold text-hg-gold mb-1">
                {bookTitle}
              </h3>
            )}
            {bookAuthor && (
              <p className="text-hg-parchment/70 mb-4">{bookAuthor}</p>
            )}
          </>
        )}

        <div className="grid grid-cols-2 gap-2 text-sm">
          <div>
            <span className="text-hg-parchment/50">{t('borrowings.borrowedAt')}</span>
            <p className="text-hg-parchment">{formatDate(borrowing.borrowed_at)}</p>
          </div>
          <div>
            <span className="text-hg-parchment/50">{t('borrowings.dueDate')}</span>
            <p className={isBookOverdue ? 'text-red-400' : 'text-hg-parchment'}>
              {formatDate(borrowing.due_date)}
            </p>
          </div>
          {borrowing.returned_at && (
            <div className="col-span-2">
              <span className="text-hg-parchment/50">{t('borrowings.returnedAt')}</span>
              <p className="text-hg-parchment">{formatDate(borrowing.returned_at)}</p>
            </div>
          )}
        </div>

        {borrowing.user && user?.role === 'librarian' && (
          <div className="mt-3 pt-3 border-t border-hg-gold/10">
            <span className="text-sm text-hg-parchment/50">Borrowed by:</span>
            <p className="text-hg-parchment">{borrowing.user.name}</p>
          </div>
        )}
      </div>

      {user?.role === 'librarian' && isActive && onReturn && (
        <div className="mt-4 pt-4 border-t border-hg-gold/10">
          <Button
            variant="secondary"
            size="sm"
            fullWidth
            onClick={() => onReturn(borrowing)}
            isLoading={isReturning}
          >
            {t('books.return')}
          </Button>
        </div>
      )}
    </Card>
  );
}

