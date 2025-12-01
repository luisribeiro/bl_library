import { api } from '@config/api';

interface ForgotPasswordPayload {
  email: string;
}

interface ResetPasswordPayload {
  reset_password_token: string;
  password: string;
  password_confirmation: string;
}

export const authService = {
  forgotPassword: async (data: ForgotPasswordPayload): Promise<void> => {
    await api.post('/auth/password', { user: data });
  },

  resetPassword: async (data: ResetPasswordPayload): Promise<void> => {
    await api.put('/auth/password', { user: data });
  },
};

