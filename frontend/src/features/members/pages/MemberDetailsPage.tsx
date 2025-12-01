import { useState } from 'react';
import { useParams, Link } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { Card, Button, Badge, Spinner, Alert, Modal } from '@shared/components/ui';
import { useMember, usePromoteToLibrarian } from '../hooks/useMembers';
import { useBorrowings } from '@features/borrowings/hooks/useBorrowings';
import { BorrowingCard } from '@features/borrowings/components/BorrowingCard';
import { getErrorMessage } from '@config/api';
import { formatDate } from '@shared/utils';

export function MemberDetailsPage() {
  const { t } = useTranslation();
  const { id } = useParams<{ id: string }>();
  const [showPromoteModal, setShowPromoteModal] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);

  const { data: member, isLoading, error: fetchError } = useMember(Number(id));
  const { data: borrowingsData } = useBorrowings({ page: 1, per_page: 10 });
  const promoteMutation = usePromoteToLibrarian();

  const handlePromote = async () => {
    try {
      setError(null);
      await promoteMutation.mutateAsync(Number(id));
      setSuccess(t('members.promotionSuccess'));
      setShowPromoteModal(false);
    } catch (err) {
      setError(getErrorMessage(err));
      setShowPromoteModal(false);
    }
  };

  if (isLoading) {
    return (
      <div className="flex justify-center py-12">
        <Spinner size="lg" />
      </div>
    );
  }

  if (fetchError || !member) {
    return (
      <div className="text-center py-12">
        <Alert variant="error">{fetchError ? getErrorMessage(fetchError) : t('errors.notFound')}</Alert>
        <Link to="/members" className="mt-4 inline-block">
          <Button variant="secondary">{t('common.back')}</Button>
        </Link>
      </div>
    );
  }

  const isLibrarian = member.role === 'librarian';

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      <div className="flex items-center gap-4">
        <Link to="/members">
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
              <Badge variant={isLibrarian ? 'info' : 'default'}>
                {isLibrarian ? t('members.librarian') : t('members.member')}
              </Badge>
            </div>

            <h1 className="text-3xl font-display font-bold text-hg-gold mb-2">
              {member.name}
            </h1>
            <p className="text-xl text-hg-parchment/80 mb-6">{member.email}</p>

            <div className="text-sm text-hg-parchment/50">
              Member since: {formatDate(member.created_at)}
            </div>
          </div>

          {!isLibrarian && (
            <div className="min-w-[200px]">
              <Button onClick={() => setShowPromoteModal(true)} fullWidth>
                {t('members.promoteToLibrarian')}
              </Button>
            </div>
          )}
        </div>
      </Card>

      {borrowingsData && borrowingsData.data.length > 0 && (
        <Card variant="elevated">
          <h2 className="text-xl font-display font-semibold text-hg-gold mb-4">
            {t('borrowings.title')}
          </h2>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {borrowingsData.data.slice(0, 4).map((borrowing) => (
              <BorrowingCard key={borrowing.id} borrowing={borrowing} />
            ))}
          </div>
        </Card>
      )}

      <Modal
        isOpen={showPromoteModal}
        onClose={() => setShowPromoteModal(false)}
        title={t('members.promoteToLibrarian')}
      >
        <p className="text-hg-parchment mb-6">{t('members.confirmPromotion')}</p>
        <div className="flex gap-3 justify-end">
          <Button variant="secondary" onClick={() => setShowPromoteModal(false)}>
            {t('common.cancel')}
          </Button>
          <Button onClick={handlePromote} isLoading={promoteMutation.isPending}>
            {t('common.confirm')}
          </Button>
        </div>
      </Modal>
    </div>
  );
}

