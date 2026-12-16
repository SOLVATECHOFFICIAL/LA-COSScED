import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { ArrowRight, BookOpen, Calendar, ShieldCheck, Users } from 'lucide-react';
import heroCampusImage from '../assets/images/lasued_epe_campus_hero_1797425569169.jpg';
import studyCommonsImage from '../assets/images/student_study_commons_1797425567519.jpg';
import seminarHallImage from '../assets/images/digital_seminar_hall_1797425568095.jpg';
import {
  DEMO_ANNOUNCEMENTS,
  DEMO_DEPARTMENTS,
  DEMO_EVENTS,
  PLATFORM_BRAND,
  PLATFORM_CAPABILITIES,
} from '../data/foundationData';
import { Logo } from '../components/ui/Logo';
import { ButtonLink } from '../components/ui/Button';
import { Card } from '../components/ui/Card';
import { StageTwoBanner } from '../components/ui/States';
import { AnnouncementCard } from '../components/domain/AnnouncementCard';
import { DepartmentCard } from '../components/domain/DepartmentCard';
import { EventCard } from '../components/domain/EventCard';

export const HomePage: React.FC = () => {
  const [heroImgError, setHeroImgError] = useState(false);
  const [communityImgError, setCommunityImgError] = useState(false);
  const [eventImgError, setEventImgError] = useState(false);

  return (
    <div>
      {/* 1. Welcome Hero Section */}
      <section className="border-b border-slate-200 dark:border-slate-800 bg-[#FAF9F6] dark:bg-[#050E1E]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 sm:py-14 lg:py-16">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-12 items-stretch">
            <div className="lg:col-span-6 flex flex-col justify-between">
              <div>
                <p className="text-xs sm:text-sm font-medium text-slate-600 dark:text-slate-400">
                  {PLATFORM_BRAND.institution}
                </p>

                <h1 className="mt-3 font-editorial text-[clamp(2.2rem,4vw,3.5rem)] font-bold leading-[1.1] tracking-tight text-[#081B3E] dark:text-white text-balance">
                  {PLATFORM_BRAND.subtitle}
                </h1>

                <p className="mt-5 text-base sm:text-lg text-slate-600 dark:text-slate-300 leading-relaxed max-w-xl">
                  A unified student community and academic portal built for clarity,
                  connection, and scholarly growth across COSScED at LASUED Epe.
                </p>

                <div className="mt-8 flex flex-wrap items-center gap-3.5">
                  <ButtonLink to="/register" variant="primary" size="lg">
                    <span>Create Student Account</span>
                    <ArrowRight className="w-4 h-4" aria-hidden="true" />
                  </ButtonLink>
                  <ButtonLink to="/login" variant="outline" size="lg">
                    <span>Student Sign In</span>
                  </ButtonLink>
                </div>
              </div>

              <div className="mt-10 pt-6 border-t border-slate-200 dark:border-slate-800 flex items-center gap-4">
                <Logo size="md" showWordmark={false} />
                <div className="text-sm leading-snug">
                  <p className="font-semibold text-[#081B3E] dark:text-[#EAB308]">
                    {PLATFORM_BRAND.motto}
                  </p>
                  <p className="text-slate-600 dark:text-slate-400">
                    Education · Student Community · Academic Excellence
                  </p>
                </div>
              </div>
            </div>

            <div className="lg:col-span-6">
              <div className="relative h-full min-h-[280px] sm:min-h-[360px] lg:min-h-[440px] rounded-xl overflow-hidden border border-slate-200 dark:border-slate-800 bg-[#081B3E]">
                {!heroImgError ? (
                  <img
                    src={heroCampusImage}
                    alt="University students walking across a modern campus courtyard in Lagos State during golden hour"
                    referrerPolicy="no-referrer"
                    onError={() => setHeroImgError(true)}
                    className="w-full h-full object-cover"
                  />
                ) : (
                  <div className="w-full h-full flex flex-col items-center justify-center p-8 text-center text-white">
                    <BookOpen className="w-10 h-10 text-[#EAB308] mb-3" />
                    <p className="font-editorial text-xl font-semibold">
                      LA&rsquo;COSScED Digital Community
                    </p>
                  </div>
                )}
                <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-black/80 via-black/40 to-transparent p-5 sm:p-6">
                  <p className="text-xs font-medium text-[#EAB308]">
                    Stage 1 Foundation · Visual Campus Theme
                  </p>
                  <p className="text-sm sm:text-base font-medium text-white mt-0.5">
                    {PLATFORM_BRAND.name} — {PLATFORM_BRAND.subtitle}
                  </p>
                </div>
              </div>
            </div>
          </div>

          <div className="mt-10">
            <StageTwoBanner
              title="Stage 1 Platform Foundation"
              message="This release establishes the public interface, navigation routes, and dual-theme design system. Cards marked Demonstration Preview are placeholders ahead of Stage 2 Supabase integration."
            />
          </div>
        </div>
      </section>

      {/* 2. Platform Features — What Students Can Do */}
      <section className="py-16 lg:py-20 border-b border-slate-200 dark:border-slate-800 bg-white dark:bg-[#08152B]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="max-w-2xl">
            <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70 dark:text-[#EAB308]">
              Platform Capabilities
            </p>
            <h2 className="mt-2 font-editorial text-3xl sm:text-4xl font-bold text-[#081B3E] dark:text-white text-balance">
              Designed like a modern digital commons and academic portal.
            </h2>
            <p className="mt-3 text-sm sm:text-base text-slate-600 dark:text-slate-300 leading-relaxed">
              Every module in LA&rsquo;COSScED is structured to connect students with trusted
              academic resources, verified announcements, and peer collaboration.
            </p>
          </div>

          <div className="mt-10 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
            {PLATFORM_CAPABILITIES.map((cap) => (
              <Card key={cap.id} className="bg-[#FAF9F6] dark:bg-[#0B1A34]">
                <p className="font-mono text-xs font-semibold text-[#D99B06] tabular-nums">
                  {cap.index}
                </p>
                <h3 className="mt-3 font-editorial text-xl font-bold text-[#081B3E] dark:text-white">
                  {cap.title}
                </h3>
                <p className="mt-2 text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
                  {cap.description}
                </p>
              </Card>
            ))}
          </div>
        </div>
      </section>

      {/* 3. Latest Public Announcements (Demonstration Preview) */}
      <section className="py-16 lg:py-20 border-b border-slate-200 dark:border-slate-800 bg-[#FAF9F6] dark:bg-[#050E1E]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
            <div>
              <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70 dark:text-[#EAB308]">
                Public Noticeboard · Demonstration Preview
              </p>
              <h2 className="mt-2 font-editorial text-3xl font-bold text-[#081B3E] dark:text-white">
                Latest Announcements
              </h2>
            </div>
            <Link
              to="/announcements"
              className="inline-flex items-center gap-1.5 text-sm font-semibold text-[#081B3E] dark:text-[#EAB308] hover:underline underline-offset-4 whitespace-nowrap shrink-0"
            >
              <span>All Announcements</span>
              <ArrowRight className="w-4 h-4" aria-hidden="true" />
            </Link>
          </div>

          <div className="mt-8 grid grid-cols-1 md:grid-cols-3 gap-6">
            {DEMO_ANNOUNCEMENTS.map((announcement) => (
              <AnnouncementCard key={announcement.id} announcement={announcement} />
            ))}
          </div>
        </div>
      </section>

      {/* 4. College Community Introduction */}
      <section className="py-16 lg:py-20 border-b border-slate-200 dark:border-slate-800 bg-white dark:bg-[#08152B]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-12 items-stretch">
            <div className="lg:col-span-5">
              <div className="relative h-full min-h-[260px] rounded-xl overflow-hidden border border-slate-200 dark:border-slate-800 bg-slate-100 dark:bg-[#0B1A34]">
                {!communityImgError ? (
                  <img
                    src={studyCommonsImage}
                    alt="University students collaborating around a sunlit wooden library table"
                    referrerPolicy="no-referrer"
                    onError={() => setCommunityImgError(true)}
                    className="w-full h-full object-cover"
                  />
                ) : (
                  <div className="w-full h-full flex items-center justify-center p-8">
                    <Users className="w-10 h-10 text-[#D99B06]" />
                  </div>
                )}
              </div>
            </div>

            <div className="lg:col-span-7 flex flex-col justify-center">
              <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70 dark:text-[#EAB308]">
                College Community
              </p>
              <h2 className="mt-2 font-editorial text-3xl sm:text-4xl font-bold text-[#081B3E] dark:text-white text-balance">
                One shared space for COSScED scholars at Epe Campus.
              </h2>
              <p className="mt-4 text-sm sm:text-base text-slate-600 dark:text-slate-300 leading-relaxed max-w-2xl">
                LA&rsquo;COSScED brings academic life and community dialogue together without noisy
                group chats or scattered links. Students will connect by department and level,
                collaborate on coursework, and receive updates directly from verified class
                representatives.
              </p>

              <div className="mt-6 flex flex-wrap items-center gap-3">
                <ButtonLink to="/community" variant="secondary" size="md">
                  <span>Explore Community Hub</span>
                  <ArrowRight className="w-4 h-4" aria-hidden="true" />
                </ButtonLink>
                <ButtonLink to="/academics" variant="outline" size="md">
                  <span>Academic Section</span>
                </ButtonLink>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 5. Departments Preview Section */}
      <section className="py-16 lg:py-20 border-b border-slate-200 dark:border-slate-800 bg-[#FAF9F6] dark:bg-[#050E1E]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
            <div>
              <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70 dark:text-[#EAB308]">
                Academic Directory · Demonstration Preview
              </p>
              <h2 className="mt-2 font-editorial text-3xl font-bold text-[#081B3E] dark:text-white">
                Departments Overview
              </h2>
            </div>
            <Link
              to="/departments"
              className="inline-flex items-center gap-1.5 text-sm font-semibold text-[#081B3E] dark:text-[#EAB308] hover:underline underline-offset-4 whitespace-nowrap shrink-0"
            >
              <span>View Departments</span>
              <ArrowRight className="w-4 h-4" aria-hidden="true" />
            </Link>
          </div>

          <div className="mt-8 grid grid-cols-1 md:grid-cols-3 gap-6">
            {DEMO_DEPARTMENTS.map((dept) => (
              <DepartmentCard key={dept.id} department={dept} />
            ))}
          </div>
        </div>
      </section>

      {/* 6. Upcoming Events Preview Section */}
      <section className="py-16 lg:py-20 border-b border-slate-200 dark:border-slate-800 bg-white dark:bg-[#08152B]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 items-stretch">
            <div className="lg:col-span-7 flex flex-col justify-between">
              <div>
                <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
                  <div>
                    <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70 dark:text-[#EAB308]">
                      Campus Calendar · Demonstration Preview
                    </p>
                    <h2 className="mt-2 font-editorial text-3xl font-bold text-[#081B3E] dark:text-white">
                      Upcoming Events
                    </h2>
                  </div>
                  <Link
                    to="/events"
                    className="inline-flex items-center gap-1.5 text-sm font-semibold text-[#081B3E] dark:text-[#EAB308] hover:underline underline-offset-4 whitespace-nowrap shrink-0"
                  >
                    <span>Events Page</span>
                    <ArrowRight className="w-4 h-4" aria-hidden="true" />
                  </Link>
                </div>

                <div className="mt-8 grid grid-cols-1 sm:grid-cols-2 gap-6">
                  {DEMO_EVENTS.map((event) => (
                    <EventCard key={event.id} event={event} />
                  ))}
                </div>
              </div>
            </div>

            <div className="lg:col-span-5">
              <div className="relative h-full min-h-[260px] rounded-xl overflow-hidden border border-slate-200 dark:border-slate-800 bg-slate-100 dark:bg-[#0B1A34]">
                {!eventImgError ? (
                  <img
                    src={seminarHallImage}
                    alt="Contemporary university lecture and digital seminar hall"
                    referrerPolicy="no-referrer"
                    onError={() => setEventImgError(true)}
                    className="w-full h-full object-cover"
                  />
                ) : (
                  <div className="w-full h-full flex items-center justify-center p-8">
                    <Calendar className="w-10 h-10 text-[#D99B06]" />
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 7. Account & Student Portal Entry Points */}
      <section className="py-16 lg:py-20 bg-[#FAF9F6] dark:bg-[#050E1E]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <Card className="p-8 sm:p-10 bg-[#081B3E] dark:bg-[#0B1A34] text-white border-slate-800">
            <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-8">
              <div className="max-w-2xl">
                <div className="flex items-center gap-2 text-xs font-semibold uppercase tracking-widest text-[#EAB308]">
                  <ShieldCheck className="w-4 h-4" aria-hidden="true" />
                  <span>Ready for Stage 2 Onboarding</span>
                </div>
                <h2 className="mt-2 font-editorial text-2xl sm:text-3xl font-bold text-white text-balance">
                  Join the LA&rsquo;COSScED digital portal.
                </h2>
                <p className="mt-3 text-sm sm:text-base text-slate-300 leading-relaxed">
                  Preview the student registration and sign-in workflows, or explore the Student
                  Dashboard structure prepared for Supabase authentication.
                </p>
              </div>

              <div className="flex flex-wrap items-center gap-3 shrink-0">
                <ButtonLink to="/register" variant="primary" size="lg">
                  Register Account
                </ButtonLink>
                <ButtonLink
                  to="/login"
                  variant="outline"
                  size="lg"
                  className="border-white/30 text-white hover:bg-white/10"
                >
                  Login
                </ButtonLink>
                <ButtonLink
                  to="/dashboard"
                  variant="ghost"
                  size="lg"
                  className="text-slate-200 hover:bg-white/10 hover:text-white"
                >
                  Student Portal
                </ButtonLink>
              </div>
            </div>
          </Card>
        </div>
      </section>
    </div>
  );
};
