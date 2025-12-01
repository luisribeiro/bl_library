import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { PAGINATION } from '@shared/constants';
import { Button, Spinner, EmptyState, Pagination, Alert, Modal } from '@shared/components/ui';
import { useMembers, usePromoteToLibrarian } from '../hooks/useMembers';
import { MemberCard } from '../components/MemberCard';
import type { User } from '@shared/types';
import { getErrorMessage } from '@config/api';

type RoleFilter = 'member' | 'librarian' | undefined;

export function MembersPage() {
  const { t } = useTranslation();
  const [role, setRole] = useState<RoleFilter>(undefined);
  const [page, setPage] = useState(1);
  const [promotingMember, setPromotingMember] = useState<User | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);

  const filters = {
    ...(role ? { role } : {}),
    page,
    per_page: PAGINATION.DEFAULT_PER_PAGE,
  };

  const { data, isLoading, error: fetchError } = useMembers(filters);

  const promoteMutation = usePromoteToLibrarian();

  const handlePromote = async () => {
    if (!promotingMember) return;

    try {
      setError(null);
      await promoteMutation.mutateAsync(promotingMember.id);
      setSuccess(t('members.promotionSuccess'));
      setPromotingMember(null);
    } catch (err) {
      setError(getErrorMessage(err));
      setPromotingMember(null);
    }
  };

  const roleOptions: { value: RoleFilter; label: string }[] = [
    { value: undefined, label: 'All' },
    { value: 'member', label: t('members.member') },
    { value: 'librarian', label: t('members.librarian') },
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
      <h1 className="text-3xl font-display font-bold text-hg-gold">{t('members.title')}</h1>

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
        {roleOptions.map((option) => (
          <Button
            key={option.value ?? 'all'}
            variant={role === option.value ? 'primary' : 'secondary'}
            size="sm"
            onClick={() => {
              setRole(option.value);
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
                d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"
              />
            </svg>
          }
          title={t('members.noMembers')}
        />
      ) : (
        <>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
            {data.data.map((member) => (
              <MemberCard
                key={member.id}
                member={member}
                onPromote={(m) => setPromotingMember(m)}
                isPromoting={promoteMutation.isPending && promotingMember?.id === member.id}
              />
            ))}
          </div>

          {data.pagination && data.pagination.total_pages > 1 && (
            <div className="mt-6">
              <Pagination
                currentPage={data.pagination.current_page}
                totalPages={data.pagination.total_pages}
                onPageChange={setPage}
              />
            </div>
          )}
        </>
      )}

      <Modal
        isOpen={!!promotingMember}
        onClose={() => setPromotingMember(null)}
        title={t('members.promoteToLibrarian')}
      >
        <p className="text-hg-parchment mb-6">
          {t('members.confirmPromotion')}
        </p>
        <p className="text-hg-gold font-medium mb-6">{promotingMember?.name}</p>
        <div className="flex gap-3 justify-end">
          <Button variant="secondary" onClick={() => setPromotingMember(null)}>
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

