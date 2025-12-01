import { createContext, useContext, useState, useEffect, ReactNode, useCallback } from 'react';
import type { User, AuthResponse, LoginCredentials, SignupData } from '@shared/types';
import {
  getStoredToken,
  setStoredToken,
  removeStoredToken,
  getStoredUser,
  setStoredUser,
  removeStoredUser,
} from '@shared/utils';
import { api, getErrorMessage } from '@config/api';
import { queryClient } from '@config/queryClient';

interface AuthContextType {
  user: User | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  login: (credentials: LoginCredentials) => Promise<void>;
  signup: (data: SignupData) => Promise<void>;
  logout: () => Promise<void>;
  updateUser: (user: User) => void;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

interface AuthProviderProps {
  children: ReactNode;
}

export function AuthProvider({ children }: AuthProviderProps) {
  const [user, setUser] = useState<User | null>(null);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    const token = getStoredToken();
    const storedUser = getStoredUser<User>();

    if (token && storedUser) {
      setUser(storedUser);
    }
    setIsLoading(false);
  }, []);

  const login = useCallback(async (credentials: LoginCredentials) => {
    try {
      const response = await api.post<AuthResponse>('/auth/login', {
        user: credentials,
      });
      const { token, user } = response.data;

      setStoredToken(token);
      setStoredUser(user);
      setUser(user);
    } catch (error) {
      throw new Error(getErrorMessage(error));
    }
  }, []);

  const signup = useCallback(async (data: SignupData) => {
    try {
      const response = await api.post<AuthResponse>('/auth/signup', {
        user: data,
      });
      const { token, user } = response.data;

      setStoredToken(token);
      setStoredUser(user);
      setUser(user);
    } catch (error) {
      throw new Error(getErrorMessage(error));
    }
  }, []);

  const logout = useCallback(async () => {
    try {
      await api.delete('/auth/logout');
    } catch {
    } finally {
      removeStoredToken();
      removeStoredUser();
      setUser(null);
      queryClient.clear();
    }
  }, []);

  const updateUser = useCallback((updatedUser: User) => {
    setStoredUser(updatedUser);
    setUser(updatedUser);
  }, []);

  const value: AuthContextType = {
    user,
    isAuthenticated: !!user,
    isLoading,
    login,
    signup,
    logout,
    updateUser,
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextType {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}

