import { useState } from 'react';
import { useParams, useNavigate, Link } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { useAuth } from '@shared/contexts/AuthContext';
import { Card, Button, Badge, Spinner, Alert, Modal } from '@shared/components/ui';
import { useBook, useDeleteBook } from '../hooks/useBooks';
import { useBorrowBook } from '@features/borrowings/hooks/useBorrowings';
import { getErrorMessage } from '@config/api';

export function BookDetailsPage() {
  const { t } = useTranslation();
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const { user } = useAuth();
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);

  const { data: book, isLoading, error: fetchError } = useBook(Number(id));
  const deleteMutation = useDeleteBook();
  const borrowMutation = useBorrowBook();

  const isLibrarian = user?.role === 'librarian';
  const isAvailable = book && book.available_copies > 0;

  const handleDelete = async () => {
    try {
      await deleteMutation.mutateAsync(Number(id));
      navigate('/books');
    } catch (err) {
      setError(getErrorMessage(err));
      setShowDeleteModal(false);
    }
  };

  const handleBorrow = async () => {
    try {
      setError(null);
      await borrowMutation.mutateAsync(Number(id));
      setSuccess(t('books.borrowSuccess'));
    } catch (err) {
      setError(getErrorMessage(err));
    }
  };

  if (isLoading) {
    return (
      <div className="flex justify-center py-12">
        <Spinner size="lg" />
      </div>
    );
  }

  if (fetchError || !book) {
    return (
      <div className="text-center py-12">
        <Alert variant="error">{fetchError ? getErrorMessage(fetchError) : t('errors.notFound')}</Alert>
        <Link to="/books" className="mt-4 inline-block">
          <Button variant="secondary">{t('common.back')}</Button>
        </Link>
      </div>
    );
  }

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      <div className="flex items-center gap-4">
        <Link to="/books">
          <Button variant="ghost" size="sm">
            <svg className="w-4 h-4 mr-2" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
            </svg>
            {t('common.back')}
          </Button>
        </Link>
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

      <Card variant="elevated">
        <div className="flex flex-col md:flex-row md:items-start md:justify-between gap-6">
          <div className="flex-1">
            <div className="flex items-center gap-3 mb-4">
              <Badge variant={isAvailable ? 'success' : 'danger'}>
                {isAvailable ? t('books.available') : t('books.outOfStock')}
              </Badge>
              <span className="text-hg-parchment/60">{book.genre}</span>
            </div>

            <h1 className="text-3xl font-display font-bold text-hg-gold mb-2">{book.title}</h1>
            <p className="text-xl text-hg-parchment/80 mb-6">{book.author}</p>

            <div className="grid grid-cols-2 gap-4 text-sm">
              <div>
                <span className="text-hg-parchment/50">{t('books.isbn')}</span>
                <p className="text-hg-parchment">{book.isbn}</p>
              </div>
              <div>
                <span className="text-hg-parchment/50">{t('books.totalCopies')}</span>
                <p className="text-hg-parchment">{book.total_copies}</p>
              </div>
              <div>
                <span className="text-hg-parchment/50">{t('books.availableCopies')}</span>
                <p className="text-hg-parchment">{book.available_copies}</p>
              </div>
            </div>
          </div>

          <div className="flex flex-col gap-3 min-w-[200px]">
            {user?.role === 'member' && isAvailable && (
              <Button onClick={handleBorrow} isLoading={borrowMutation.isPending} fullWidth>
                {t('books.borrow')}
              </Button>
            )}

            {isLibrarian && (
              <>
                <Link to={`/books/${book.id}/edit`}>
                  <Button variant="secondary" fullWidth>
                    {t('common.edit')}
                  </Button>
                </Link>
                <Button variant="danger" onClick={() => setShowDeleteModal(true)} fullWidth>
                  {t('common.delete')}
                </Button>
              </>
            )}
          </div>
        </div>
      </Card>

      <Modal
        isOpen={showDeleteModal}
        onClose={() => setShowDeleteModal(false)}
        title={t('books.deleteBook')}
      >
        <p className="text-hg-parchment mb-6">{t('books.confirmDelete')}</p>
        <div className="flex gap-3 justify-end">
          <Button variant="secondary" onClick={() => setShowDeleteModal(false)}>
            {t('common.cancel')}
          </Button>
          <Button variant="danger" onClick={handleDelete} isLoading={deleteMutation.isPending}>
            {t('common.delete')}
          </Button>
        </div>
      </Modal>
    </div>
  );
}

