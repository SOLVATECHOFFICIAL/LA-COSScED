import React from 'react';

interface FooterProps {
  onNavigate: (sectionId: string) => void;
}

export const Footer: React.FC<FooterProps> = ({ onNavigate }) => {
  return (
    <footer className="bg-[#081B3E] text-white border-t border-white/10">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div className="grid grid-cols-1 md:grid-cols-12 gap-8 pb-10 border-b border-white/10">
          <div className="md:col-span-6 flex items-start gap-4">
            <img
              src="/lacossced-logo.webp"
              alt="LA'COSScED Official Crest"
              className="w-14 h-14 object-contain shrink-0 bg-white/5 rounded-lg p-1"
            />
            <div>
              <p className="font-editorial text-xl font-bold tracking-tight">LA&rsquo;COSScED</p>
              <p className="mt-1 text-sm text-slate-300 max-w-md leading-relaxed">
                The Digital Community of the College of Social Sciences and Education (COSScED),
                Lagos State University of Education, Epe Campus.
              </p>
              <p className="mt-2 text-xs font-medium text-[#EAB308]">Connect · Learn · Grow</p>
            </div>
          </div>

          <div className="md:col-span-3 space-y-2.5 text-sm">
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">
              Community Sections
            </p>
            <ul className="space-y-2 text-slate-300">
              <li>
                <button
                  type="button"
                  onClick={() => onNavigate('programs')}
                  className="hover:text-white transition-colors cursor-pointer"
                >
                  Academic Departments
                </button>
              </li>
              <li>
                <button
                  type="button"
                  onClick={() => onNavigate('resources')}
                  className="hover:text-white transition-colors cursor-pointer"
                >
                  Resource Hub
                </button>
              </li>
              <li>
                <button
                  type="button"
                  onClick={() => onNavigate('events')}
                  className="hover:text-white transition-colors cursor-pointer"
                >
                  Campus Events
                </button>
              </li>
              <li>
                <button
                  type="button"
                  onClick={() => onNavigate('circles')}
                  className="hover:text-white transition-colors cursor-pointer"
                >
                  Peer Study Circles
                </button>
              </li>
            </ul>
          </div>

          <div className="md:col-span-3 space-y-2.5 text-sm">
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">
              Campus Location
            </p>
            <p className="text-slate-300 leading-relaxed">
              Lagos State University of Education (LASUED), Epe Campus, Km 7 Epe-Ijebu Ode Road,
              Epe, Lagos State.
            </p>
          </div>
        </div>

        <div className="pt-6 flex flex-col sm:flex-row items-center justify-between gap-4 text-xs text-slate-400">
          <p>&copy; {new Date().getFullYear()} LA&rsquo;COSScED · LASUED Epe Digital Community.</p>
          <p>College of Social Sciences and Education</p>
        </div>
      </div>
    </footer>
  );
};
