import React from 'react';
import { UserCheck } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { EmptyState, StageTwoBanner } from '../components/ui/States';
import { ButtonLink } from '../components/ui/Button';

export const ProfilePage: React.FC = () => {
  return (
    <div>
      <PageHeader
        kicker="Student Account"
        title="Student Profile"
        description="Manage your verified identity, department enrollment, and academic level."
        breadcrumbCurrent="Profile"
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-8">
        <StageTwoBanner
          title="Profile Data Requires Authenticated Session"
          message="No student profile is loaded in Stage 1. Personal records and verification statuses will load securely from PostgreSQL in Stage 2."
        />

        <EmptyState
          icon={<UserCheck className="w-5 h-5" />}
          title="No active student profile"
          description="Sign in or register once Stage 2 Supabase Authentication is connected to view your department, academic level, and approval status."
          action={
            <div className="flex flex-wrap items-center justify-center gap-3">
              <ButtonLink to="/login" variant="primary" size="md">
                Go to Login
              </ButtonLink>
              <ButtonLink to="/register" variant="outline" size="md">
                Go to Register
              </ButtonLink>
            </div>
          }
        />
      </div>
    </div>
  );
};
