import {
  AnnouncementRecord,
  DepartmentRecord,
  EventRecord,
} from '../lib/supabase/types';

/**
 * STAGE 1 DEMONSTRATION CONTENT
 *
 * Every item in this file is explicitly marked `isDemonstrationPreview: true`.
 * Official LASUED COSScED departments, college announcements, and campus events
 * will be loaded from Supabase in Stage 2 rather than hardcoded as genuine facts.
 */

export const PLATFORM_BRAND = {
  name: "LA'COSScED",
  subtitle: 'The Digital Community of COSScED, LASUED Epe.',
  motto: 'Connect · Learn · Grow',
  institution: 'Lagos State University of Education (LASUED), Epe Campus',
  logoPath: '/images/lacossced-logo.webp',
} as const;

export const DEMO_ANNOUNCEMENTS: AnnouncementRecord[] = [
  {
    id: 'demo-ann-1',
    title: 'Demonstration Preview: Platform Foundation Ready for Stage 2 Sync',
    summary:
      'This preview card illustrates how official college notices, academic calendar updates, and verified departmental circulars will appear once live records connect in Stage 2.',
    category: 'Demonstration Preview',
    publishedLabel: 'Stage 1 Preview',
    sourceLabel: 'Platform Placeholder',
    isDemonstrationPreview: true,
  },
  {
    id: 'demo-ann-2',
    title: 'Demonstration Preview: Student Verification & Department Onboarding Flow',
    summary:
      'Upcoming Supabase integration will enable student registration approval, level-based study hubs, and authenticated departmental portals.',
    category: 'Demonstration Preview',
    publishedLabel: 'Stage 1 Preview',
    sourceLabel: 'Platform Placeholder',
    isDemonstrationPreview: true,
  },
  {
    id: 'demo-ann-3',
    title: 'Demonstration Preview: Academic Resource Repository Structure',
    summary:
      'Lecture summaries, course outlines, and verified study materials will be organized by department and academic level upon backend connection.',
    category: 'Demonstration Preview',
    publishedLabel: 'Stage 1 Preview',
    sourceLabel: 'Platform Placeholder',
    isDemonstrationPreview: true,
  },
];

export const DEMO_DEPARTMENTS: DepartmentRecord[] = [
  {
    id: 'demo-dept-1',
    code: 'DEMO-01',
    name: 'Demonstration Unit: Social Sciences Education',
    facultyScope: 'Stage 1 Placeholder · Awaiting Official Directory',
    description:
      'Structural preview card representing social science education disciplines. Official COSScED department titles and records will load from Supabase in Stage 2.',
    isDemonstrationPreview: true,
  },
  {
    id: 'demo-dept-2',
    code: 'DEMO-02',
    name: 'Demonstration Unit: Educational Foundations',
    facultyScope: 'Stage 1 Placeholder · Awaiting Official Directory',
    description:
      'Structural preview card representing pedagogy and educational foundation units. Official departmental listings will be synchronized from verified college records.',
    isDemonstrationPreview: true,
  },
  {
    id: 'demo-dept-3',
    code: 'DEMO-03',
    name: 'Demonstration Unit: Civic & Community Studies',
    facultyScope: 'Stage 1 Placeholder · Awaiting Official Directory',
    description:
      'Structural preview card demonstrating how students will browse departmental cohorts, study links, and level representatives in Stage 2.',
    isDemonstrationPreview: true,
  },
];

export const DEMO_EVENTS: EventRecord[] = [
  {
    id: 'demo-evt-1',
    title: 'Demonstration Preview: Academic Seminar & Orientation Layout',
    dateLabel: 'Date Pending Stage 2',
    timeLabel: 'Schedule Placeholder',
    locationLabel: 'LASUED Epe Campus (Demo)',
    description:
      'Preview entry showing how college seminars, colloquiums, and departmental briefings will be scheduled and displayed once live event feeds are connected.',
    isDemonstrationPreview: true,
  },
  {
    id: 'demo-evt-2',
    title: 'Demonstration Preview: Student Community Gathering Slot',
    dateLabel: 'Date Pending Stage 2',
    timeLabel: 'Schedule Placeholder',
    locationLabel: 'COSScED Commons (Demo)',
    description:
      'Placeholder event card illustrating calendar metadata, location formatting, and future registration readiness.',
    isDemonstrationPreview: true,
  },
];

export const PLATFORM_CAPABILITIES = [
  {
    id: 'connect',
    index: '01',
    title: 'Connect Across COSScED',
    description:
      'Discover peers across academic levels, follow verified student updates, and participate in structured college-wide discussions once Stage 2 launches.',
  },
  {
    id: 'learn',
    index: '02',
    title: 'Structured Academic Hub',
    description:
      'Access organized course materials, departmental study guides, and academic notices tailored to your registered department and level.',
  },
  {
    id: 'grow',
    index: '03',
    title: 'Verified Student Identity',
    description:
      'Protected student profiles, transparent approval workflows, and dedicated Head of Class (HOC) coordination backed by role-based permissions.',
  },
  {
    id: 'realtime',
    index: '04',
    title: 'Timely Campus Updates',
    description:
      'Receive reliable announcements, event schedules, and real-time notifications without clutter or unverified rumours.',
  },
];

export const ROUTE_CATALOG = {
  public: [
    { path: '/', label: 'Home' },
    { path: '/announcements', label: 'Announcements' },
    { path: '/departments', label: 'Departments' },
    { path: '/events', label: 'Events' },
    { path: '/community', label: 'Community' },
    { path: '/about', label: 'About' },
  ],
  auth: [
    { path: '/login', label: 'Login' },
    { path: '/register', label: 'Register' },
  ],
  studentPortal: [
    { path: '/dashboard', label: 'Student Dashboard' },
    { path: '/academics', label: 'Academics' },
    { path: '/notifications', label: 'Notifications' },
    { path: '/profile', label: 'Profile' },
  ],
} as const;
