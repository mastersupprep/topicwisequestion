/*
  # Fix chapters table schema

  1. Schema Updates
    - Add `course_id` column to `chapters` table
    - Add foreign key constraint to link chapters with courses
    - Update indexes for better performance

  2. Security
    - Maintain existing RLS policies
*/

-- Add course_id column to chapters table
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'chapters' AND column_name = 'course_id'
  ) THEN
    ALTER TABLE chapters ADD COLUMN course_id uuid;
  END IF;
END $$;

-- Add foreign key constraint
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.table_constraints
    WHERE constraint_name = 'chapters_course_id_fkey'
  ) THEN
    ALTER TABLE chapters ADD CONSTRAINT chapters_course_id_fkey 
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE;
  END IF;
END $$;

-- Add index for better performance
CREATE INDEX IF NOT EXISTS idx_chapters_course_id ON chapters(course_id);

-- Update existing chapters to link with courses (if any exist)
-- This assumes you want to link chapters with units through subjects
UPDATE chapters 
SET course_id = (
  SELECT s.course_id 
  FROM subjects s 
  JOIN units u ON s.id = u.subject_id 
  WHERE u.id = chapters.unit_id
  LIMIT 1
)
WHERE course_id IS NULL AND unit_id IS NOT NULL;