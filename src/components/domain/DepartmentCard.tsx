import React from 'react';
import { Card } from '../ui/Card';
import { DepartmentRecord } from '../../lib/supabase/types';

interface DepartmentCardProps {
  department: DepartmentRecord;
}

export const DepartmentCard: React.FC<DepartmentCardProps> = ({ department }) => {
  return (
    <Card interactive className="flex flex-col justify-between h-full">
      <div>
        <div className="flex flex-wrap items-center gap-2 text-xs text-slate-500 dark:text-slate-400">
          <span className="font-mono font-semibold text-[#081B3E] dark:text-[#EAB308]">
            {department.code}
          </span>
          <span aria-hidden="true">·</span>
          <span>{department.facultyScope}</span>
        </div>

        <h3 className="mt-3 font-editorial text-xl font-bold text-[#081B3E] dark:text-white leading-snug">
          {department.name}
        </h3>

        <p className="mt-2.5 text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
          {department.description}
        </p>
      </div>

      {department.isDemonstrationPreview && (
        <p className="mt-5 pt-4 border-t border-slate-100 dark:border-slate-800 text-xs text-slate-500 dark:text-slate-400">
          Demonstration preview — official COSScED records pending Stage 2.
        </p>
      )}
    </Card>
  );
};
