import { useTranslation } from 'react-i18next';
import { useAuth } from '@shared/contexts/AuthContext';
import { MemberDashboard } from '../components/MemberDashboard';
import { LibrarianDashboard } from '../components/LibrarianDashboard';

export function DashboardPage() {
  const { t } = useTranslation();
  const { user } = useAuth();

  return (
    <div className="!space-y-8">
      <div>
        <h1 className="text-3xl font-display font-bold text-hg-gold !mb-2">
          {t('dashboard.title')}
        </h1>
        <p className="text-hg-parchment/70">
          {t('dashboard.welcome')}, {user?.name}!
        </p>
      </div>

      {user?.role === 'librarian' ? <LibrarianDashboard /> : <MemberDashboard />}
    </div>
  );
}

