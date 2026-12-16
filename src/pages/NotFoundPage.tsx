import React from 'react';
import { EmptyState } from '../components/ui/States';
import { ButtonLink } from '../components/ui/Button';

export const NotFoundPage: React.FC = () => {
  return (
    <div className="max-w-2xl mx-auto px-4 py-20">
      <EmptyState
        title="Page not found"
        description="The page you requested does not exist on LA'COSScED. Return to the homepage to continue exploring."
        action={
          <ButtonLink to="/" variant="primary" size="md">
            Back to Home
          </ButtonLink>
        }
      />
    </div>
  );
};
