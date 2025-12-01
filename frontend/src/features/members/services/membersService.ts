import { api } from '@config/api';
import type { User, PaginatedResponse, Pagination } from '@shared/types';

interface MembersFilters {
  role?: 'member' | 'librarian';
  page?: number;
  per_page?: number;
}

interface MembersApiResponse {
  data: User[];
  meta?: {
    total: number;
    page: number;
    per_page: number;
    total_pages: number;
  };
  pagination?: Pagination;
}

export const membersService = {
  getMembers: async (filters?: MembersFilters): Promise<PaginatedResponse<User>> => {
    const params = new URLSearchParams();
    if (filters?.role) params.append('role', filters.role);
    if (filters?.page) params.append('page', filters.page.toString());
    if (filters?.per_page) params.append('per_page', filters.per_page.toString());

    const response = await api.get<MembersApiResponse>(`/users?${params.toString()}`);
    const responseData = response.data;

    if (responseData.pagination) {
      return {
        data: responseData.data,
        pagination: responseData.pagination,
      };
    }

    if (responseData.meta) {
      return {
        data: responseData.data,
        pagination: {
          current_page: responseData.meta.page,
          total_pages: responseData.meta.total_pages,
          total_count: responseData.meta.total,
          per_page: responseData.meta.per_page,
        },
      };
    }

    return {
      data: responseData.data,
      pagination: {
        current_page: filters?.page || 1,
        total_pages: 1,
        total_count: responseData.data.length,
        per_page: filters?.per_page || 10,
      },
    };
  },

  getMember: async (id: number): Promise<User> => {
    const response = await api.get<User>(`/users/${id}`);
    return response.data;
  },

  promoteToLibrarian: async (id: number): Promise<User> => {
    const response = await api.patch<User>(`/users/${id}`, { role: 'librarian' });
    return response.data;
  },
};

