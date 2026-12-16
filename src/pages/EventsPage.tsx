import React from 'react';
import { Calendar } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { EmptyState, StageTwoBanner } from '../components/ui/States';
import { EventCard } from '../components/domain/EventCard';
import { DEMO_EVENTS } from '../data/foundationData';

export const EventsPage: React.FC = () => {
  return (
    <div>
      <PageHeader
        kicker="Campus Calendar"
        title="Events"
        description="Upcoming seminars, orientations, academic briefings, and student community gatherings at LASUED Epe."
        breadcrumbCurrent="Events"
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-10">
        <StageTwoBanner message="The entries below are demonstration layout previews only. Official COSScED dates, venues, and event schedules will sync from Supabase in Stage 2." />

        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          {DEMO_EVENTS.map((evt) => (
            <EventCard key={evt.id} event={evt} />
          ))}
        </div>

        <EmptyState
          icon={<Calendar className="w-5 h-5" />}
          title="Live Event Calendar Pending"
          description="Confirmed campus events and seminar RSVPs will appear here once Stage 2 backend tables are connected."
        />
      </div>
    </div>
  );
};
