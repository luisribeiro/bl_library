import { api } from '@config/api';
import type { DashboardStats } from '@shared/types';

interface DashboardApiResponse {
  data: {
    type: string;
    attributes: {
      total_books: number;
      total_borrowed: number;
      due_today_count: number;
      overdue_count: number;
    };
  };
}

export const dashboardService = {
  getStats: async (): Promise<DashboardStats> => {
    const response = await api.get<DashboardApiResponse>('/dashboard');
    const { attributes } = response.data.data;
    
    return {
      total_books: attributes.total_books,
      total_borrowed: attributes.total_borrowed,
      due_today: attributes.due_today_count,
      overdue_count: attributes.overdue_count,
    };
  },
};

