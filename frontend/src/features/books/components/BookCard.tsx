import { Link } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import type { Book } from '@shared/types';
import { Card, Badge, Button } from '@shared/components/ui';
import { useAuth } from '@shared/contexts/AuthContext';

interface BookCardProps {
  book: Book;
  onBorrow?: (book: Book) => void;
  isBorrowing?: boolean;
}

export function BookCard({ book, onBorrow, isBorrowing }: BookCardProps) {
  const { t } = useTranslation();
  const { user } = useAuth();

  const isAvailable = book.available_copies > 0;

  return (
    <Card variant="magical" className="flex flex-col h-full">
      <div className="flex-1">
        <div className="flex items-start justify-between mb-3">
          <Badge variant={isAvailable ? 'success' : 'danger'}>
            {isAvailable ? t('books.available') : t('books.outOfStock')}
          </Badge>
          <span className="text-xs text-hg-parchment/50">{book.genre}</span>
        </div>

        <Link to={`/books/${book.id}`}>
          <h3 className="text-lg font-display font-semibold text-hg-gold hover:text-hg-gold-light transition-colors mb-1">
            {book.title}
          </h3>
        </Link>

        <p className="text-hg-parchment/70 mb-2">{book.author}</p>

        <p className="text-sm text-hg-parchment/50 mb-4">ISBN: {book.isbn}</p>

        <div className="text-sm text-hg-parchment/60">
          {book.available_copies} / {book.total_copies} {t('books.availableCopies').toLowerCase()}
        </div>
      </div>

      {user?.role === 'member' && isAvailable && onBorrow && (
        <div className="mt-4 pt-4 border-t border-hg-gold/10">
          <Button
            variant="primary"
            size="sm"
            fullWidth
            onClick={() => onBorrow(book)}
            isLoading={isBorrowing}
          >
            {t('books.borrow')}
          </Button>
        </div>
      )}

      {user?.role === 'librarian' && (
        <div className="mt-4 pt-4 border-t border-hg-gold/10">
          <Link to={`/books/${book.id}/edit`}>
            <Button variant="secondary" size="sm" fullWidth>
              {t('common.edit')}
            </Button>
          </Link>
        </div>
      )}
    </Card>
  );
}

