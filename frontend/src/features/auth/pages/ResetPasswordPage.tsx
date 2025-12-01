import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Link, useNavigate, useLocation } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { ROUTES } from '@shared/constants';
import { Button, Input, Alert } from '@shared/components/ui';
import { authService } from '../services/authService';
import { getErrorMessage } from '@config/api';

const resetPasswordSchema = z
  .object({
    email: z.string().min(1, 'validation.emailRequired').email('validation.emailInvalid'),
    reset_password_token: z.string().min(1, 'validation.tokenRequired'),
    password: z.string().min(6, 'validation.passwordMin'),
    password_confirmation: z.string().min(1, 'validation.passwordRequired'),
  })
  .refine((data) => data.password === data.password_confirmation, {
    message: 'validation.passwordMatch',
    path: ['password_confirmation'],
  });

type ResetPasswordFormData = z.infer<typeof resetPasswordSchema>;

export function ResetPasswordPage() {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const location = useLocation();
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState(false);

  const emailFromState = location.state?.email || '';

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<ResetPasswordFormData>({
    resolver: zodResolver(resetPasswordSchema),
    defaultValues: {
      email: emailFromState,
    },
  });

  const onSubmit = async (data: ResetPasswordFormData) => {
    try {
      setError(null);
      await authService.resetPassword(data);
      setSuccess(true);
    } catch (err) {
      setError(getErrorMessage(err));
    }
  };

  if (success) {
    return (
      <div className="text-center">
        <div className="w-16 h-16 mx-auto mb-4 rounded-full bg-sl-green/20 flex items-center justify-center">
          <svg className="w-8 h-8 text-green-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
          </svg>
        </div>
        <h2 className="text-2xl font-display font-bold text-hg-gold mb-4">
          {t('auth.passwordResetSuccess')}
        </h2>
        <Button onClick={() => navigate(ROUTES.LOGIN)} fullWidth>
          {t('auth.login')}
        </Button>
      </div>
    );
  }

  return (
    <div>
      <h2 className="text-2xl font-display font-bold text-hg-gold mb-6 text-center">
        {t('auth.resetPassword')}
      </h2>

      {error && (
        <Alert variant="error" onClose={() => setError(null)} className="mb-4">
          {error}
        </Alert>
      )}

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
        <Input
          label={t('auth.email')}
          type="email"
          autoComplete="email"
          error={errors.email?.message ? t(errors.email.message) : undefined}
          {...register('email')}
        />

        <Input
          label={t('auth.token')}
          type="text"
          error={errors.reset_password_token?.message ? t(errors.reset_password_token.message) : undefined}
          {...register('reset_password_token')}
        />

        <Input
          label={t('auth.newPassword')}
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
          {t('auth.resetPassword')}
        </Button>
      </form>

      <p className="mt-6 text-center">
        <Link to={ROUTES.LOGIN} className="text-hg-gold hover:text-hg-gold-light">
          {t('common.back')} {t('auth.login')}
        </Link>
      </p>
    </div>
  );
}

