import React from 'react';
import { Calendar, MapPin } from 'lucide-react';
import { Card } from '../ui/Card';
import { EventRecord } from '../../lib/supabase/types';

interface EventCardProps {
  event: EventRecord;
}

export const EventCard: React.FC<EventCardProps> = ({ event }) => {
  return (
    <Card interactive className="flex flex-col justify-between h-full">
      <div>
        <div className="flex flex-wrap items-center gap-2 text-xs text-slate-500 dark:text-slate-400">
          <span className="inline-flex items-center gap-1.5 font-mono font-semibold text-[#081B3E] dark:text-[#EAB308]">
            <Calendar className="w-3.5 h-3.5" aria-hidden="true" />
            <span>{event.dateLabel}</span>
          </span>
          <span aria-hidden="true">·</span>
          <span>{event.timeLabel}</span>
        </div>

        <h3 className="mt-3 font-editorial text-xl font-bold text-[#081B3E] dark:text-white leading-snug">
          {event.title}
        </h3>

        <p className="mt-2 text-xs text-slate-500 dark:text-slate-400 flex items-center gap-1.5">
          <MapPin className="w-3.5 h-3.5 shrink-0" aria-hidden="true" />
          <span>{event.locationLabel}</span>
        </p>

        <p className="mt-3 text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
          {event.description}
        </p>
      </div>

      {event.isDemonstrationPreview && (
        <p className="mt-5 pt-4 border-t border-slate-100 dark:border-slate-800 text-xs text-slate-500 dark:text-slate-400">
          Demonstration preview — live campus calendar connects in Stage 2.
        </p>
      )}
    </Card>
  );
};
