export type ProgramCategory = 'Social Sciences' | 'Education & Digital';

export interface DepartmentProgram {
  id: string;
  code: string;
  name: string;
  degree: string;
  category: ProgramCategory;
  facultyLead: string;
  summary: string;
  coreCourses: string[];
}

export type ResourceType = 'Lecture Notes' | 'Past Questions' | 'Research Guide';

export interface AcademicResource {
  id: string;
  courseCode: string;
  title: string;
  department: string;
  level: '100L' | '200L' | '300L' | '400L';
  type: ResourceType;
  semester: string;
  contributor: string;
  updatedAt: string;
  summary: string;
  keyTopics: string[];
  readingList: string[];
}

export interface CampusEvent {
  id: string;
  title: string;
  date: string;
  time: string;
  venue: string;
  host: string;
  category: string;
  seatsRemaining: number;
  description: string;
}

export interface StudyCircle {
  id: string;
  name: string;
  department: string;
  level: '100L' | '200L' | '300L' | '400L';
  schedule: string;
  location: string;
  memberCount: number;
  coordinator: string;
}

export const DEPARTMENTS: DepartmentProgram[] = [
  {
    id: 'eco-ed',
    code: 'COSS-ECO',
    name: 'Economics Education',
    degree: 'B.Sc. (Ed.) Economics',
    category: 'Social Sciences',
    facultyLead: 'Dr. A. O. Balogun',
    summary:
      'Equips future educators and policy analysts with quantitative microeconomics, development theory, and classroom pedagogy tailored to Nigerian secondary and tertiary institutions.',
    coreCourses: ['ECO 101 Principles of Economics', 'EDU 204 Curriculum Design', 'ECO 312 Nigerian Economic Policy'],
  },
  {
    id: 'pol-ed',
    code: 'COSS-POL',
    name: 'Political Science Education',
    degree: 'B.Sc. (Ed.) Political Science',
    category: 'Social Sciences',
    facultyLead: 'Dr. F. K. Adeyemi',
    summary:
      'Explores constitutional governance, comparative African politics, civic leadership, and instructional methodologies for civic and government education.',
    coreCourses: ['POL 102 Introduction to Political Thought', 'POL 215 Nigerian Constitutional Law', 'EDU 308 Civic Pedagogy'],
  },
  {
    id: 'geo-ed',
    code: 'COSS-GEO',
    name: 'Geography & Environmental Education',
    degree: 'B.Sc. (Ed.) Geography',
    category: 'Social Sciences',
    facultyLead: 'Dr. T. S. Ogunleye',
    summary:
      'Combines coastal Lagos environmental field studies, GIS spatial analysis, and climate literacy to prepare environmental educators and planners.',
    coreCourses: ['GEO 104 Physical Geomorphology', 'GEO 221 Intro to GIS & Mapping', 'GEO 318 Coastal Zone Management'],
  },
  {
    id: 'sos-ed',
    code: 'COSS-SOS',
    name: 'Social Studies & Civic Education',
    degree: 'B.Ed. Social Studies',
    category: 'Social Sciences',
    facultyLead: 'Mrs. R. M. Lawal',
    summary:
      'Integrates sociology, cultural heritage, community development, and peace education across Lagos State primary and junior secondary curricula.',
    coreCourses: ['SOS 101 Foundations of Social Studies', 'SOS 208 Community Fieldwork', 'EDU 314 Instructional Media'],
  },
  {
    id: 'fnd-ed',
    code: 'COSS-FND',
    name: 'Educational Foundations & Counselling',
    degree: 'B.Ed. Guidance & Counselling',
    category: 'Education & Digital',
    facultyLead: 'Prof. O. A. Sowunmi',
    summary:
      'Develops school counsellors and educational psychologists grounded in developmental assessment, inclusive schooling, and student wellbeing.',
    coreCourses: ['EDU 101 History & Philosophy of Education', 'EDU 212 Adolescent Psychology', 'EDU 405 Practicum in Counselling'],
  },
  {
    id: 'csc-ed',
    code: 'COSS-DIG',
    name: 'Educational Technology & Digital Studies',
    degree: 'B.Sc. (Ed.) Educational Technology',
    category: 'Education & Digital',
    facultyLead: 'Mr. I. B. Oladipo',
    summary:
      'Bridges instructional design, classroom software integration, and digital research tools for modern learning environments across Epe and Lagos.',
    coreCourses: ['EDT 105 Digital Literacy for Educators', 'EDT 214 Interactive Media Design', 'EDT 319 LMS & Assessment Systems'],
  },
];

export const ACADEMIC_RESOURCES: AcademicResource[] = [
  {
    id: 'res-eco-201',
    courseCode: 'ECO 201',
    title: 'Intermediate Microeconomic Theory & Market Structures',
    department: 'Economics Education',
    level: '200L',
    type: 'Lecture Notes',
    semester: 'Harmattan Semester',
    contributor: 'COSScED Academic Committee',
    updatedAt: 'October 2026',
    summary:
      'Comprehensive lecture synthesis covering consumer choice under budget constraints, elasticity calculations, production isoquants, and imperfect competition models.',
    keyTopics: [
      'Indifference curve analysis and marginal rate of substitution',
      'Short-run vs. long-run cost curves and economies of scale',
      'Monopoly pricing, price discrimination, and Cournot duopoly',
      'Welfare economics and deadweight loss evaluation',
    ],
    readingList: [
      'Varian, H. R. — Intermediate Microeconomics (9th Edition)',
      'Aboyade, O. — Integrated Economics: A Study of Developing Economies',
    ],
  },
  {
    id: 'res-edu-301',
    courseCode: 'EDU 301',
    title: 'Educational Research Methods & Statistical Analysis',
    department: 'Educational Foundations & Counselling',
    level: '300L',
    type: 'Research Guide',
    semester: 'Rain Semester',
    contributor: 'Epe Research Colloquium Desk',
    updatedAt: 'November 2026',
    summary:
      'Step-by-step field manual for drafting undergraduate research proposals, selecting sampling frames in Lagos State schools, and running chi-square or t-tests.',
    keyTopics: [
      'Formulating testable research questions and null hypotheses',
      'Probability and purposive sampling in school districts',
      'Questionnaire reliability (Cronbach alpha) and pilot testing',
      'APA 7th edition citation formatting for LASUED projects',
    ],
    readingList: [
      'Nworgu, B. G. — Educational Research: Basic Issues and Methodology',
      'Creswell, J. W. — Educational Research: Planning, Conducting, and Evaluating',
    ],
  },
  {
    id: 'res-pol-102',
    courseCode: 'POL 102',
    title: 'Past Examination Archive: Introduction to African Politics',
    department: 'Political Science Education',
    level: '100L',
    type: 'Past Questions',
    semester: 'Harmattan Semester',
    contributor: 'LASUED Epe Student Archive',
    updatedAt: 'September 2026',
    summary:
      'Annotated compilation of five-year examination scripts with marking-guide outlines on pre-colonial governance, independence movements, and federalism.',
    keyTopics: [
      'Comparative colonial administrative structures in West Africa',
      'Evolution of Nigerian federalism from 1954 to the Fourth Republic',
      'Role of civil society and electoral commissions in democratic consolidation',
    ],
    readingList: [
      'Ake, C. — Democracy and Development in Africa',
      'Anifowose, R. & Enemuo, F. — Elements of Politics',
    ],
  },
  {
    id: 'res-geo-221',
    courseCode: 'GEO 221',
    title: 'Fundamentals of Geographic Information Systems & Cartography',
    department: 'Geography & Environmental Education',
    level: '200L',
    type: 'Lecture Notes',
    semester: 'Rain Semester',
    contributor: 'Epe Spatial Lab',
    updatedAt: 'November 2026',
    summary:
      'Practical lab handbook introducing vector vs. raster data models, coordinate reference systems, and thematic mapping of the Epe Lagoon watershed.',
    keyTopics: [
      'Map projections, UTM Zone 31N, and scale transformations',
      'Digitizing field coordinates from GPS surveys around Epe',
      'Land-use change visualization using open-source QGIS layers',
    ],
    readingList: [
      'Longley, P. et al. — Geographic Information Science and Systems',
      'LASUED Geography Lab Manual (Epe Field Edition)',
    ],
  },
  {
    id: 'res-edt-105',
    courseCode: 'EDT 105',
    title: 'Digital Pedagogy & Classroom Presentation Toolkit',
    department: 'Educational Technology & Digital Studies',
    level: '100L',
    type: 'Lecture Notes',
    semester: 'Harmattan Semester',
    contributor: 'LA’COSScED Digital Fellows',
    updatedAt: 'October 2026',
    summary:
      'Hands-on orientation guide helping 100-level students structure slide decks, organize cloud study folders, and evaluate credible academic sources online.',
    keyTopics: [
      'Designing accessible visual aids for secondary classroom instruction',
      'Managing citations and collaborative study documents',
      'Digital safety, academic integrity, and open educational resources',
    ],
    readingList: [
      'UNESCO ICT Competency Framework for Teachers',
      'LA’COSScED Student Digital Onboarding Handbook',
    ],
  },
  {
    id: 'res-sos-402',
    courseCode: 'SOS 402',
    title: 'Teaching Practice Preparation & Lesson Plan Dossier',
    department: 'Social Studies & Civic Education',
    level: '400L',
    type: 'Research Guide',
    semester: 'Harmattan Semester',
    contributor: 'Teaching Practice Coordination Unit',
    updatedAt: 'December 2026',
    summary:
      'Complete checklist and sample behavioural-objective lesson plans for final-year students posted to partner secondary schools across Epe and Ibeju-Lekki.',
    keyTopics: [
      'Writing measurable cognitive, affective, and psychomotor objectives',
      'Classroom management techniques and formative questioning',
      'Supervisor observation rubric and weekly reflective logbook',
    ],
    readingList: [
      'LASUED Teaching Practice Student Handbook',
      'Farrant, J. S. — Principles and Practice of Education',
    ],
  },
];

export const CAMPUS_EVENTS: CampusEvent[] = [
  {
    id: 'evt-orientation',
    title: 'COSScED Freshers Digital Orientation & Portal Clinic',
    date: 'Jan 14, 2027',
    time: '10:00 AM – 1:00 PM',
    venue: 'COSScED Main Auditorium, Epe Campus',
    host: 'LA’COSScED Executive Council',
    category: 'Orientation',
    seatsRemaining: 42,
    description:
      'Guided onboarding for newly admitted 100L and Direct Entry students covering course registration, study archives, and departmental mentorship pairings.',
  },
  {
    id: 'evt-colloquium',
    title: 'Epe Annual Colloquium on Social Sciences & Inclusive Education',
    date: 'Feb 04, 2027',
    time: '11:00 AM – 3:30 PM',
    venue: 'Senate Chambers Annex, LASUED Epe',
    host: 'Dean’s Office & Student Research Desk',
    category: 'Academic Seminar',
    seatsRemaining: 28,
    description:
      'Faculty keynote addresses and final-year student paper presentations examining coastal sustainability, civic literacy, and technology in Lagos public schools.',
  },
  {
    id: 'evt-tp-briefing',
    title: 'Teaching Practice Pre-Deployment Workshop',
    date: 'Feb 19, 2027',
    time: '9:30 AM – 12:30 PM',
    venue: 'Lecture Theatre B, Epe Campus',
    host: 'Teaching Practice Coordination Unit',
    category: 'Practicum Briefing',
    seatsRemaining: 65,
    description:
      'Mandatory readiness workshop for 300L and 400L educators covering instructional media preparation, attendance protocols, and school placement guidelines.',
  },
];

export const STUDY_CIRCLES: StudyCircle[] = [
  {
    id: 'grp-eco-200',
    name: 'Quantitative Economics Peer Guild',
    department: 'Economics Education',
    level: '200L',
    schedule: 'Tuesdays · 4:00 PM',
    location: 'Epe Main Library, Commons Table 3',
    memberCount: 24,
    coordinator: 'Toluwanimi Adesina',
  },
  {
    id: 'grp-pol-100',
    name: 'Constitutional & Civic Debate Forum',
    department: 'Political Science Education',
    level: '100L',
    schedule: 'Wednesdays · 3:30 PM',
    location: 'COSScED Seminar Room 2',
    memberCount: 31,
    coordinator: 'Chukwuemeka Okafor',
  },
  {
    id: 'grp-geo-300',
    name: 'Epe GIS & Field Mapping Lab Group',
    department: 'Geography & Environmental Education',
    level: '300L',
    schedule: 'Thursdays · 2:00 PM',
    location: 'Spatial Studies Studio, Epe',
    memberCount: 18,
    coordinator: 'Aishat Yusuf',
  },
  {
    id: 'grp-edu-400',
    name: 'Final-Year Project & Thesis Clinic',
    department: 'Educational Foundations & Counselling',
    level: '400L',
    schedule: 'Fridays · 11:00 AM',
    location: 'Digital Commons Wing, Epe',
    memberCount: 29,
    coordinator: 'Samuel Babatunde',
  },
];
