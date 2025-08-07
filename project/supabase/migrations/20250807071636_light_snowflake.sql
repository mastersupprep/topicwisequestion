/*
  # Create AI Question Classifier Database Schema

  1. New Tables
    - `exams` - Store exam information
    - `courses` - Store course information linked to exams
    - `chapters` - Store chapters linked to courses
    - `topics` - Store topics linked to chapters
    - `questions` - Store all questions
    - `questions_topic_wise` - Store classified questions with topic assignments

  2. Security
    - Enable RLS on all tables
    - Add policies for authenticated users to read their data
    - Add policies for system operations

  3. Indexes
    - Add performance indexes for frequent queries
    - Foreign key constraints for data integrity
*/

-- Create exams table
CREATE TABLE IF NOT EXISTS exams (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create courses table
CREATE TABLE IF NOT EXISTS courses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  exam_id uuid REFERENCES exams(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create chapters table
CREATE TABLE IF NOT EXISTS chapters (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id uuid REFERENCES courses(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create topics table
CREATE TABLE IF NOT EXISTS topics (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  chapter_id uuid REFERENCES chapters(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create questions table
CREATE TABLE IF NOT EXISTS questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id uuid REFERENCES courses(id) ON DELETE CASCADE,
  question_text text NOT NULL,
  options jsonb,
  correct_answer text,
  explanation text,
  difficulty_level text DEFAULT 'medium',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create questions_topic_wise table
CREATE TABLE IF NOT EXISTS questions_topic_wise (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  question_id uuid REFERENCES questions(id) ON DELETE CASCADE,
  topic_id uuid REFERENCES topics(id) ON DELETE CASCADE,
  confidence_score decimal(3,2) DEFAULT 0.00,
  classification_method text DEFAULT 'ml',
  processed_at timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now()
);

-- Enable Row Level Security
ALTER TABLE exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE chapters ENABLE ROW LEVEL SECURITY;
ALTER TABLE topics ENABLE ROW LEVEL SECURITY;
ALTER TABLE questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE questions_topic_wise ENABLE ROW LEVEL SECURITY;

-- Create policies for reading data (public access for now)
CREATE POLICY "Anyone can read exams"
  ON exams FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Anyone can read courses"
  ON courses FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Anyone can read chapters"
  ON chapters FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Anyone can read topics"
  ON topics FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Anyone can read questions"
  ON questions FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Anyone can read questions_topic_wise"
  ON questions_topic_wise FOR SELECT
  TO anon, authenticated
  USING (true);

-- Create policies for inserting/updating data
CREATE POLICY "Anyone can insert questions_topic_wise"
  ON questions_topic_wise FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Anyone can update questions_topic_wise"
  ON questions_topic_wise FOR UPDATE
  TO anon, authenticated
  USING (true);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_courses_exam_id ON courses(exam_id);
CREATE INDEX IF NOT EXISTS idx_chapters_course_id ON chapters(course_id);
CREATE INDEX IF NOT EXISTS idx_topics_chapter_id ON topics(chapter_id);
CREATE INDEX IF NOT EXISTS idx_questions_course_id ON questions(course_id);
CREATE INDEX IF NOT EXISTS idx_questions_topic_wise_question_id ON questions_topic_wise(question_id);
CREATE INDEX IF NOT EXISTS idx_questions_topic_wise_topic_id ON questions_topic_wise(topic_id);