import { Spinner } from './Spinner';

export function LoadingScreen() {
  return (
    <div className="min-h-screen flex flex-col items-center justify-center bg-hg-dark">
      <Spinner size="lg" />
      <p className="mt-4 text-hg-parchment/60 font-display">Loading...</p>
    </div>
  );
}

