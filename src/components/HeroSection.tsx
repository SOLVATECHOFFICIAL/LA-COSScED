import React, { useState } from 'react';
import { ArrowRight, BookOpen } from 'lucide-react';
import heroCampusImage from '../assets/images/lasued_epe_campus_hero_1797425569169.jpg';

interface HeroSectionProps {
  onExploreResources: () => void;
  onViewEvents: () => void;
}

const METRICS = [
  { value: '06', label: 'Academic Departments', context: 'Social Sciences & Education' },
  { value: '1,420+', label: 'Student Members', context: '100L – 400L Epe Cohort' },
  { value: '48', label: 'Verified Course Archives', context: 'Notes & Past Questions' },
  { value: 'Epe', label: 'LASUED Campus Hub', context: 'Lagos State University of Education' },
];

export const HeroSection: React.FC<HeroSectionProps> = ({ onExploreResources, onViewEvents }) => {
  const [imgError, setImgError] = useState(false);

  return (
    <section id="top" className="border-b border-slate-200/80 bg-[#FAF9F6]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-10 pb-12 lg:pt-14 lg:pb-16">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-12 items-stretch">
          {/* Left Editorial Statement */}
          <div className="lg:col-span-6 flex flex-col justify-between py-2">
            <div>
              <p className="text-xs sm:text-sm font-medium tracking-wide text-slate-600 mb-4">
                Lagos State University of Education · Epe Campus
              </p>

              <h1 className="font-editorial text-[clamp(2.25rem,4vw,3.65rem)] font-bold leading-[1.1] tracking-tight text-[#081B3E] text-balance max-w-xl">
                The Digital Community of COSScED, LASUED Epe.
              </h1>

              <p className="mt-5 text-base sm:text-lg text-slate-600 leading-relaxed max-w-xl">
                A unified academic and student commons built to help College of Social Sciences and Education
                scholars connect with peers, access verified course materials, and grow through campus initiatives.
              </p>

              <div className="mt-8 flex flex-wrap items-center gap-4">
                <button
                  type="button"
                  onClick={onExploreResources}
                  className="inline-flex items-center gap-2 px-6 py-3 text-sm font-semibold text-white bg-[#081B3E] hover:bg-[#102B5C] rounded-lg transition-colors whitespace-nowrap shrink-0 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#D99B06]"
                >
                  <span>Explore Academic Hub</span>
                  <ArrowRight className="w-4 h-4" />
                </button>

                <button
                  type="button"
                  onClick={onViewEvents}
                  className="inline-flex items-center gap-2 px-4 py-3 text-sm font-semibold text-[#081B3E] hover:text-[#102B5C] hover:underline underline-offset-4 decoration-[#D99B06] decoration-2 transition-colors whitespace-nowrap shrink-0 cursor-pointer"
                >
                  <span>View Campus Calendar</span>
                </button>
              </div>
            </div>

            <div className="mt-10 pt-6 border-t border-slate-200 flex items-center gap-4">
              <img
                src="/lacossced-logo.webp"
                alt="LA'COSScED Crest Emblem"
                className="w-12 h-12 object-contain shrink-0"
              />
              <div className="text-sm text-slate-600 leading-snug">
                <p className="font-semibold text-[#081B3E]">Connect · Learn · Grow</p>
                <p>Official student-led digital network for COSScED scholars</p>
              </div>
            </div>
          </div>

          {/* Right Architectural Campus Frame */}
          <div className="lg:col-span-6">
            <div className="relative h-full min-h-[300px] sm:min-h-[380px] lg:min-h-[460px] rounded-xl overflow-hidden border border-slate-200 bg-[#081B3E]">
              {!imgError ? (
                <img
                  src={heroCampusImage}
                  alt="Students walking across the Lagos State University of Education Epe Campus academic courtyard at golden hour"
                  referrerPolicy="no-referrer"
                  onError={() => setImgError(true)}
                  className="w-full h-full lg:h-full object-cover"
                />
              ) : (
                <div className="w-full h-full flex flex-col items-center justify-center p-8 text-center bg-gradient-to-br from-[#081B3E] to-[#102B5C] text-white">
                  <BookOpen className="w-10 h-10 text-[#D99B06] mb-3" />
                  <p className="font-editorial text-xl font-semibold">COSScED Academic Courtyard</p>
                  <p className="text-sm text-slate-300 mt-1">LASUED Epe Campus</p>
                </div>
              )}
              <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-black/80 via-black/40 to-transparent p-5 sm:p-6">
                <p className="text-xs font-medium text-[#EAB308]">Epe Campus Grounds</p>
                <p className="text-sm sm:text-base font-medium text-white mt-0.5">
                  College of Social Sciences &amp; Education · Lagos State University of Education
                </p>
              </div>
            </div>
          </div>
        </div>

        {/* Full-Width 4-Column Institutional Summary Strip */}
        <div className="mt-10 pt-8 border-t border-slate-200 grid grid-cols-2 lg:grid-cols-4 gap-6 lg:gap-8">
          {METRICS.map((item) => (
            <div key={item.label} className="space-y-1">
              <div className="font-mono text-2xl sm:text-3xl font-semibold text-[#081B3E] tabular-nums">
                {item.value}
              </div>
              <div className="text-sm font-semibold text-slate-900">{item.label}</div>
              <div className="text-xs text-slate-500">{item.context}</div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
};
