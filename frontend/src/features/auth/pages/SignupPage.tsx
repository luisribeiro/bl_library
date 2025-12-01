import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Link, useNavigate } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { useAuth } from '@shared/contexts/AuthContext';
import { ROUTES } from '@shared/constants';
import { Button, Input, Alert } from '@shared/components/ui';

const signupSchema = z
  .object({
    name: z.string().min(1, 'validation.nameRequired'),
    email: z.string().min(1, 'validation.emailRequired').email('validation.emailInvalid'),
    password: z.string().min(6, 'validation.passwordMin'),
    password_confirmation: z.string().min(1, 'validation.passwordRequired'),
  })
  .refine((data) => data.password === data.password_confirmation, {
    message: 'validation.passwordMatch',
    path: ['password_confirmation'],
  });

type SignupFormData = z.infer<typeof signupSchema>;

export function SignupPage() {
  const { t } = useTranslation();
  const { signup } = useAuth();
  const navigate = useNavigate();
  const [error, setError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<SignupFormData>({
    resolver: zodResolver(signupSchema),
  });

  const onSubmit = async (data: SignupFormData) => {
    try {
      setError(null);
      await signup(data);
      navigate(ROUTES.DASHBOARD, { replace: true });
    } catch (err) {
      setError(err instanceof Error ? err.message : t('errors.generic'));
    }
  };

  return (
    <div>
      <h2 className="text-2xl font-display font-bold text-hg-gold mb-6 text-center">
        {t('auth.signup')}
      </h2>

      {error && (
        <Alert variant="error" onClose={() => setError(null)} className="mb-4">
          {error}
        </Alert>
      )}

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
        <Input
          label={t('auth.name')}
          type="text"
          autoComplete="name"
          error={errors.name?.message ? t(errors.name.message) : undefined}
          {...register('name')}
        />

        <Input
          label={t('auth.email')}
          type="email"
          autoComplete="email"
          error={errors.email?.message ? t(errors.email.message) : undefined}
          {...register('email')}
        />

        <Input
          label={t('auth.password')}
          type="password"
          autoComplete="new-password"
          error={errors.password?.message ? t(errors.password.message) : undefined}
          {...register('password')}
        />

        <Input
          label={t('auth.confirmPassword')}
          type="password"
          autoComplete="new-password"
          error={errors.password_confirmation?.message ? t(errors.password_confirmation.message) : undefined}
          {...register('password_confirmation')}
        />

        <Button type="submit" fullWidth isLoading={isSubmitting}>
          {t('auth.signup')}
        </Button>
      </form>

      <p className="mt-6 text-center text-hg-parchment/60">
        {t('auth.hasAccount')}{' '}
        <Link to={ROUTES.LOGIN} className="text-hg-gold hover:text-hg-gold-light">
          {t('auth.login')}
        </Link>
      </p>
    </div>
  );
}

