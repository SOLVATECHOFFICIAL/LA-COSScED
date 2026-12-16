/**
 * Stage 2 Supabase Domain Schema Types (Type-only contracts).
 * Prepared for PostgreSQL tables, RLS policies, and Auth metadata.
 */

export type UserRole = 'student' | 'hoc' | 'developer_admin';

export type ApprovalStatus = 'pending_verification' | 'approved' | 'suspended';

export interface DepartmentRecord {
  id: string;
  code: string;
  name: string;
  facultyScope: string;
  description: string;
  isDemonstrationPreview: boolean;
}

export interface StudentProfile {
  id: string;
  fullName: string;
  email: string;
  matricNumber?: string;
  departmentId: string | null;
  academicLevel: '100L' | '200L' | '300L' | '400L';
  role: UserRole;
  approvalStatus: ApprovalStatus;
  createdAt: string;
}

export interface AnnouncementRecord {
  id: string;
  title: string;
  summary: string;
  category: string;
  publishedLabel: string;
  sourceLabel: string;
  isDemonstrationPreview: boolean;
}

export interface EventRecord {
  id: string;
  title: string;
  dateLabel: string;
  timeLabel: string;
  locationLabel: string;
  description: string;
  isDemonstrationPreview: boolean;
}

export interface NotificationRecord {
  id: string;
  title: string;
  body: string;
  createdAt: string;
  isRead: boolean;
}

export interface AcademicMaterialRecord {
  id: string;
  title: string;
  departmentId: string;
  level: '100L' | '200L' | '300L' | '400L';
  materialType: string;
  storagePath: string;
}

export interface CommunityPostRecord {
  id: string;
  authorId: string;
  title: string;
  excerpt: string;
  createdAt: string;
}
