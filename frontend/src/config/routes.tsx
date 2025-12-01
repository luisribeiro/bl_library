import { createBrowserRouter, Navigate } from 'react-router-dom';
import { ROUTES } from '@shared/constants';

import { AuthLayout } from '@shared/components/layout/AuthLayout';
import { MainLayout } from '@shared/components/layout/MainLayout';
import { PrivateRoute } from '@shared/components/layout/PrivateRoute';
import { RoleGuard } from '@shared/components/layout/RoleGuard';

import { LoginPage } from '@features/auth/pages/LoginPage';
import { SignupPage } from '@features/auth/pages/SignupPage';
import { ForgotPasswordPage } from '@features/auth/pages/ForgotPasswordPage';
import { ResetPasswordPage } from '@features/auth/pages/ResetPasswordPage';

import { DashboardPage } from '@features/dashboard/pages/DashboardPage';

import { BooksPage } from '@features/books/pages/BooksPage';
import { BookDetailsPage } from '@features/books/pages/BookDetailsPage';
import { BookFormPage } from '@features/books/pages/BookFormPage';

import { BorrowingsPage } from '@features/borrowings/pages/BorrowingsPage';

import { MembersPage } from '@features/members/pages/MembersPage';
import { MemberDetailsPage } from '@features/members/pages/MemberDetailsPage';

export const router = createBrowserRouter([
  {
    path: '/',
    element: <Navigate to={ROUTES.DASHBOARD} replace />,
  },
  {
    element: <AuthLayout />,
    children: [
      {
        path: ROUTES.LOGIN,
        element: <LoginPage />,
      },
      {
        path: ROUTES.SIGNUP,
        element: <SignupPage />,
      },
      {
        path: ROUTES.FORGOT_PASSWORD,
        element: <ForgotPasswordPage />,
      },
      {
        path: ROUTES.RESET_PASSWORD,
        element: <ResetPasswordPage />,
      },
    ],
  },
  {
    element: (
      <PrivateRoute>
        <MainLayout />
      </PrivateRoute>
    ),
    children: [
      {
        path: ROUTES.DASHBOARD,
        element: <DashboardPage />,
      },
      {
        path: ROUTES.BOOKS,
        element: <BooksPage />,
      },
      {
        path: ROUTES.BOOK_DETAILS,
        element: <BookDetailsPage />,
      },
      {
        path: ROUTES.BOOK_NEW,
        element: (
          <RoleGuard allowedRoles={['librarian']}>
            <BookFormPage />
          </RoleGuard>
        ),
      },
      {
        path: ROUTES.BOOK_EDIT,
        element: (
          <RoleGuard allowedRoles={['librarian']}>
            <BookFormPage />
          </RoleGuard>
        ),
      },
      {
        path: ROUTES.BORROWINGS,
        element: <BorrowingsPage />,
      },
      {
        path: ROUTES.MEMBERS,
        element: (
          <RoleGuard allowedRoles={['librarian']}>
            <MembersPage />
          </RoleGuard>
        ),
      },
      {
        path: ROUTES.MEMBER_DETAILS,
        element: (
          <RoleGuard allowedRoles={['librarian']}>
            <MemberDetailsPage />
          </RoleGuard>
        ),
      },
    ],
  },
]);

