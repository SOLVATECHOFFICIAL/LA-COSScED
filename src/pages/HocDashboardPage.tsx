import React from 'react';
import { RoleGatePlaceholder } from '../components/domain/RoleGatePlaceholder';

export const HocDashboardPage: React.FC = () => {
  return (
    <RoleGatePlaceholder
      areaTitle="Head of Class (HOC) Dashboard"
      requiredRole="HOC"
      description="This separate route area is reserved exclusively for verified Heads of Class. Access requires authenticated Supabase role claims and Row-Level Security policies to be configured in Stage 2."
    />
  );
};
