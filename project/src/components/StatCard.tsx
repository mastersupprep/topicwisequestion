import React from 'react';

interface StatCardProps {
  title: string;
  value: number;
  color: 'blue' | 'green' | 'orange' | 'purple';
}

const colorClasses = {
  blue: 'bg-blue-50 text-blue-600',
  green: 'bg-green-50 text-green-600',
  orange: 'bg-orange-50 text-orange-600',
  purple: 'bg-purple-50 text-purple-600',
};

export function StatCard({ title, value, color }: StatCardProps) {
  return (
    <div className={`${colorClasses[color]} p-6 rounded-xl text-center`}>
      <div className="text-3xl font-bold mb-2">{value.toLocaleString()}</div>
      <div className="text-sm font-medium opacity-80">{title}</div>
    </div>
  );
}