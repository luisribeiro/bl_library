import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Link, useNavigate, useLocation } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { useAuth } from '@shared/contexts/AuthContext';
import { ROUTES } from '@shared/constants';
import { Button, Input, Alert } from '@shared/components/ui';

const loginSchema = z.object({
  email: z.string().min(1, 'validation.emailRequired').email('validation.emailInvalid'),
  password: z.string().min(1, 'validation.passwordRequired'),
});

type LoginFormData = z.infer<typeof loginSchema>;

export function LoginPage() {
  const { t } = useTranslation();
  const { login } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [error, setError] = useState<string | null>(null);

  const from = location.state?.from?.pathname || ROUTES.DASHBOARD;

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormData>({
    resolver: zodResolver(loginSchema),
  });

  const onSubmit = async (data: LoginFormData) => {
    try {
      setError(null);
      await login(data);
      navigate(from, { replace: true });
    } catch (err) {
      setError(t('errors.generic'));
    }
  };

  return (
    <div className="!p-3">
      <h2 className="text-2xl font-display font-bold text-hg-gold mb-6 text-center">
        {t('auth.login')}
      </h2>

      {error && (
        <Alert variant="error" onClose={() => setError(null)} className="mb-4">
          {error}
        </Alert>
      )}

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
        <div className="!mt-3">
          <Input
            label={t('auth.email')}
            type="email"
            autoComplete="email"
            error={errors.email?.message ? t(errors.email.message) : undefined}
            {...register('email')}
          />
        </div>

        <div className="!mt-3">
          <Input
            label={t('auth.password')}
            type="password"
            autoComplete="current-password"
            error={errors.password?.message ? t(errors.password.message) : undefined}
            {...register('password')}
          />
        </div>

        <div className="text-right">
          <Link
            to={ROUTES.FORGOT_PASSWORD}
            className="text-sm text-hg-gold hover:text-hg-gold-light"
          >
            {t('auth.forgotPassword')}
          </Link>
        </div>

        <Button className="!mt-3" type="submit" fullWidth isLoading={isSubmitting}>
          {t('auth.login')}
        </Button>
      </form>

      <p className="mt-6 text-center text-hg-parchment/60">
        {t('auth.noAccount')}{' '}
        <Link to={ROUTES.SIGNUP} className="text-hg-gold hover:text-hg-gold-light">
          {t('auth.signup')}
        </Link>
      </p>
    </div>
  );
}

