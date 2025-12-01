import { useQuery } from '@tanstack/react-query';
import { QUERY_KEYS } from '@shared/constants';
import { dashboardService } from '../services/dashboardService';

export function useDashboard() {
  return useQuery({
    queryKey: [QUERY_KEYS.DASHBOARD],
    queryFn: () => dashboardService.getStats(),
  });
}

