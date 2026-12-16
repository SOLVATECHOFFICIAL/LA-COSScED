import React from 'react';
import { Card } from '../ui/Card';
import { AnnouncementRecord } from '../../lib/supabase/types';

interface AnnouncementCardProps {
  announcement: AnnouncementRecord;
}

export const AnnouncementCard: React.FC<AnnouncementCardProps> = ({
  announcement,
}) => {
  return (
    <Card interactive className="flex flex-col justify-between h-full">
      <div>
        <div className="flex flex-wrap items-center gap-2 text-xs text-slate-500 dark:text-slate-400">
          <span className="font-semibold text-[#081B3E] dark:text-[#EAB308]">
            {announcement.category}
          </span>
          <span aria-hidden="true">·</span>
          <span>{announcement.publishedLabel}</span>
          <span aria-hidden="true">·</span>
          <span>{announcement.sourceLabel}</span>
        </div>

        <h3 className="mt-3 font-editorial text-xl font-bold text-[#081B3E] dark:text-white leading-snug">
          {announcement.title}
        </h3>

        <p className="mt-2.5 text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
          {announcement.summary}
        </p>
      </div>

      {announcement.isDemonstrationPreview && (
        <p className="mt-5 pt-4 border-t border-slate-100 dark:border-slate-800 text-xs text-slate-500 dark:text-slate-400">
          Labelled demonstration layout — official notices connect in Stage 2.
        </p>
      )}
    </Card>
  );
};
