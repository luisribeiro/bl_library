import { Link } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import type { User } from '@shared/types';
import { Card, Badge, Button } from '@shared/components/ui';

interface MemberCardProps {
  member: User;
  onPromote?: (member: User) => void;
  isPromoting?: boolean;
}

export function MemberCard({ member, onPromote, isPromoting }: MemberCardProps) {
  const { t } = useTranslation();

  const isLibrarian = member.role === 'librarian';

  return (
    <Card variant="magical" className="flex flex-col h-full">
      <div className="flex-1">
        <div className="flex items-start justify-between mb-3">
          <Badge variant={isLibrarian ? 'info' : 'default'}>
            {isLibrarian ? t('members.librarian') : t('members.member')}
          </Badge>
        </div>

        <Link to={`/members/${member.id}`}>
          <h3 className="text-lg font-display font-semibold text-hg-gold hover:text-hg-gold-light transition-colors mb-1">
            {member.name}
          </h3>
        </Link>

        <p className="text-hg-parchment/70 break-words">{member.email}</p>
      </div>

      {!isLibrarian && onPromote && (
        <div className="mt-4 pt-4 border-t border-hg-gold/10">
          <Button
            variant="secondary"
            size="sm"
            fullWidth
            onClick={() => onPromote(member)}
            isLoading={isPromoting}
          >
            {t('members.promoteToLibrarian')}
          </Button>
        </div>
      )}
    </Card>
  );
}

