import { useEffect, useState } from 'react';
import { useParams, useNavigate, Link } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { useTranslation } from 'react-i18next';
import { Card, Button, Input, Spinner, Alert } from '@shared/components/ui';
import { useBook, useCreateBook, useUpdateBook } from '../hooks/useBooks';
import { getErrorMessage } from '@config/api';

const bookSchema = z.object({
  title: z.string().min(1, 'validation.titleRequired'),
  author: z.string().min(1, 'validation.authorRequired'),
  genre: z.string().min(1, 'validation.genreRequired'),
  isbn: z.string().min(1, 'validation.isbnRequired'),
  total_copies: z.string().min(1, 'validation.copiesRequired').refine(
    (val) => !isNaN(Number(val)) && Number(val) >= 1,
    { message: 'validation.copiesMin' }
  ),
});

type BookFormData = z.infer<typeof bookSchema>;

export function BookFormPage() {
  const { t } = useTranslation();
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const isEditing = !!id;
  const [error, setError] = useState<string | null>(null);

  const { data: book, isLoading: isLoadingBook, error: bookError } = useBook(Number(id));
  const createMutation = useCreateBook();
  const updateMutation = useUpdateBook();

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm<BookFormData>({
    resolver: zodResolver(bookSchema),
  });

  useEffect(() => {
    if (book) {
      reset({
        title: book.title,
        author: book.author,
        genre: book.genre,
        isbn: book.isbn,
        total_copies: String(book.total_copies),
      });
    }
  }, [book, reset]);

  const onSubmit = async (data: BookFormData) => {
    try {
      setError(null);
      const payload = {
        ...data,
        total_copies: Number(data.total_copies),
      };
      if (isEditing) {
        await updateMutation.mutateAsync({ id: Number(id), data: payload });
      } else {
        await createMutation.mutateAsync(payload);
      }
      navigate('/books');
    } catch (err) {
      setError(getErrorMessage(err));
    }
  };

  if (isEditing && isLoadingBook) {
    return (
      <div className="flex justify-center py-12">
        <Spinner size="lg" />
      </div>
    );
  }

  if (isEditing && bookError) {
    return (
      <div className="max-w-2xl mx-auto space-y-6">
        <div className="flex items-center gap-4">
          <Link to="/books">
            <Button variant="ghost" size="sm">
              <svg className="w-4 h-4 mr-2" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
              </svg>
              {t('common.back')}
            </Button>
          </Link>
        </div>
        <Card variant="elevated">
          <Alert variant="error">
            {getErrorMessage(bookError)}
          </Alert>
        </Card>
      </div>
    );
  }

  return (
    <div className="max-w-2xl mx-auto space-y-6">
      <div className="flex items-center gap-4">
        <Link to="/books">
          <Button variant="ghost" size="sm">
            <svg className="w-4 h-4 mr-2" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
            </svg>
            {t('common.back')}
          </Button>
        </Link>
      </div>

      <Card variant="elevated">
        <h1 className="text-2xl font-display font-bold text-hg-gold mb-6">
          {isEditing ? t('books.editBook') : t('books.addBook')}
        </h1>

        {error && (
          <Alert variant="error" onClose={() => setError(null)} className="mb-6">
            {error}
          </Alert>
        )}

        <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
          <Input
            label={t('books.bookTitle')}
            error={errors.title?.message ? t(errors.title.message) : undefined}
            {...register('title')}
          />

          <Input
            label={t('books.author')}
            error={errors.author?.message ? t(errors.author.message) : undefined}
            {...register('author')}
          />

          <Input
            label={t('books.genre')}
            error={errors.genre?.message ? t(errors.genre.message) : undefined}
            {...register('genre')}
          />

          <Input
            label={t('books.isbn')}
            error={errors.isbn?.message ? t(errors.isbn.message) : undefined}
            {...register('isbn')}
          />

          <Input
            label={t('books.totalCopies')}
            type="number"
            min={1}
            error={errors.total_copies?.message ? t(errors.total_copies.message) : undefined}
            {...register('total_copies')}
          />

          <div className="flex gap-3 pt-4">
            <Button type="submit" isLoading={isSubmitting}>
              {isEditing ? t('common.save') : t('common.create')}
            </Button>
            <Link to="/books">
              <Button type="button" variant="secondary">
                {t('common.cancel')}
              </Button>
            </Link>
          </div>
        </form>
      </Card>
    </div>
  );
}
