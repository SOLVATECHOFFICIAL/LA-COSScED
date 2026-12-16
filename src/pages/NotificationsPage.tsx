import React from 'react';
import { BellOff } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { EmptyState, StageTwoBanner } from '../components/ui/States';
import { ButtonLink } from '../components/ui/Button';

export const NotificationsPage: React.FC = () => {
  return (
    <div>
      <PageHeader
        kicker="Realtime Updates"
        title="Notifications"
        description="Departmental alerts, student verification updates, and community activity notices."
        breadcrumbCurrent="Notifications"
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-8">
        <StageTwoBanner
          title="Realtime Notifications Pending Stage 2"
          message="LA'COSScED does not display simulated notifications. Real-time alerts will stream here once Supabase Realtime and authenticated student accounts are active."
        />

        <EmptyState
          icon={<BellOff className="w-5 h-5" />}
          title="No notifications yet"
          description="You are viewing the Stage 1 foundation. Sign in after Stage 2 launch to receive approval updates and official college alerts."
          action={
            <ButtonLink to="/dashboard" variant="outline" size="md">
              Back to Dashboard
            </ButtonLink>
          }
        />
      </div>
    </div>
  );
};
