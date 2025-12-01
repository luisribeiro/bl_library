import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { QUERY_KEYS } from '@shared/constants';
import { membersService } from '../services/membersService';

interface MembersFilters {
  role?: 'member' | 'librarian';
  page?: number;
  per_page?: number;
}

export function useMembers(filters?: MembersFilters) {
  return useQuery({
    queryKey: [
      QUERY_KEYS.MEMBERS,
      filters?.role,
      filters?.page,
      filters?.per_page,
    ],
    queryFn: () => membersService.getMembers(filters),
  });
}

export function useMember(id: number) {
  return useQuery({
    queryKey: [QUERY_KEYS.MEMBERS, id],
    queryFn: () => membersService.getMember(id),
    enabled: !!id,
  });
}

export function usePromoteToLibrarian() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (id: number) => membersService.promoteToLibrarian(id),
    onSuccess: (_, id) => {
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.MEMBERS] });
      queryClient.invalidateQueries({ queryKey: [QUERY_KEYS.MEMBERS, id] });
    },
  });
}

