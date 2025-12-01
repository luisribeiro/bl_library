import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Link, useNavigate } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { ROUTES } from '@shared/constants';
import { Button, Input, Alert } from '@shared/components/ui';
import { authService } from '../services/authService';
import { getErrorMessage } from '@config/api';

const forgotPasswordSchema = z.object({
  email: z.string().min(1, 'validation.emailRequired').email('validation.emailInvalid'),
});

type ForgotPasswordFormData = z.infer<typeof forgotPasswordSchema>;

export function ForgotPasswordPage() {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState(false);

  const {
    register,
    handleSubmit,
    getValues,
    formState: { errors, isSubmitting },
  } = useForm<ForgotPasswordFormData>({
    resolver: zodResolver(forgotPasswordSchema),
  });

  const onSubmit = async (data: ForgotPasswordFormData) => {
    try {
      setError(null);
      await authService.forgotPassword(data);
      setSuccess(true);
    } catch (err) {
      setError(getErrorMessage(err));
    }
  };

  const handleContinue = () => {
    navigate(ROUTES.RESET_PASSWORD, { state: { email: getValues('email') } });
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
          {t('auth.resetEmailSent')}
        </h2>
        <p className="text-hg-parchment/60 mb-6">
          {t('auth.enterToken')}
        </p>
        <Button onClick={handleContinue} fullWidth>
          {t('common.next')}
        </Button>
      </div>
    );
  }

  return (
    <div>
      <h2 className="text-2xl font-display font-bold text-hg-gold mb-2 text-center">
        {t('auth.forgotPassword')}
      </h2>
      <p className="text-hg-parchment/60 text-center mb-6">
        {t('auth.enterEmail')}
      </p>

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

        <Button type="submit" fullWidth isLoading={isSubmitting}>
          {t('common.submit')}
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

