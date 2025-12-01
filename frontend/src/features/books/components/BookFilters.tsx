import { useForm } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { Input, Button } from '@shared/components/ui';
import type { BookFilters as BookFiltersType } from '@shared/types';

interface BookFiltersProps {
  onFilter: (filters: BookFiltersType) => void;
  initialFilters?: BookFiltersType;
}

export function BookFilters({ onFilter, initialFilters }: BookFiltersProps) {
  const { t } = useTranslation();

  const { register, handleSubmit, reset } = useForm<BookFiltersType>({
    defaultValues: initialFilters,
  });

  const onSubmit = (data: BookFiltersType) => {
    onFilter(data);
  };

  const handleClear = () => {
    reset({ q: '' });
    onFilter({});
  };

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
      <div className="flex gap-2">
        <Input
          placeholder="Title, Author, Genre"
          {...register('q')}
          className="flex-1"
        />
        <Button type="submit" size="sm">
          {t('common.search')}
        </Button>
        <Button type="button" variant="secondary" size="sm" onClick={handleClear}>
          {t('common.clear')}
        </Button>
      </div>
    </form>
  );
}
