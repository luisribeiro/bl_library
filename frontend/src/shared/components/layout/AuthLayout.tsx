import { Outlet, Navigate } from 'react-router-dom';
import { useAuth } from '@shared/contexts/AuthContext';
import { ROUTES } from '@shared/constants';
import { LoadingScreen } from '@shared/components/ui';

export function AuthLayout() {
  const { isAuthenticated, isLoading } = useAuth();

  if (isLoading) {
    return <LoadingScreen />;
  }

  if (isAuthenticated) {
    return <Navigate to={ROUTES.DASHBOARD} replace />;
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-hg-dark p-4">
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        <div className="absolute top-1/4 left-1/4 w-96 h-96 bg-hg-gold/5 rounded-full blur-3xl" />
        <div className="absolute bottom-1/4 right-1/4 w-96 h-96 bg-hg-burgundy/5 rounded-full blur-3xl" />
      </div>

      <div className="relative w-full max-w-md">
        <div className="text-center mb-8">
          <h1 className="text-4xl font-display font-bold text-hg-gold mb-2">
            Library
          </h1>
          <p className="text-hg-parchment/60">
            The magical repository of knowledge
          </p>
        </div>

        <div className="bg-hg-dark-light border border-hg-gold/20 rounded-lg p-8 shadow-magical">
          <Outlet />
        </div>
      </div>
    </div>
  );
}

