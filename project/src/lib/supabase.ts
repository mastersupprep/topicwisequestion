import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

export const supabase = createClient(supabaseUrl, supabaseKey);

export type Database = {
  public: {
    Tables: {
      exams: {
        Row: {
          id: string;
          name: string;
          description: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          name: string;
          description?: string | null;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          name?: string;
          description?: string | null;
          created_at?: string;
          updated_at?: string;
        };
      };
      courses: {
        Row: {
          id: string;
          exam_id: string;
          name: string;
          description: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          exam_id: string;
          name: string;
          description?: string | null;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          exam_id?: string;
          name?: string;
          description?: string | null;
          created_at?: string;
          updated_at?: string;
        };
      };
      chapters: {
        Row: {
          id: string;
          course_id: string;
          name: string;
          description: string | null;
          created_at: string;
          updated_at: string;
        };
      };
      topics: {
        Row: {
          id: string;
          chapter_id: string;
          name: string;
          description: string | null;
          created_at: string;
          updated_at: string;
        };
      };
      questions: {
        Row: {
          id: string;
          course_id: string;
          question_text: string;
          options: any;
          correct_answer: string | null;
          explanation: string | null;
          difficulty_level: string;
          created_at: string;
          updated_at: string;
        };
      };
      questions_topic_wise: {
        Row: {
          id: string;
          question_id: string;
          topic_id: string;
          confidence_score: number;
          classification_method: string;
          processed_at: string;
          created_at: string;
        };
        Insert: {
          id?: string;
          question_id: string;
          topic_id: string;
          confidence_score?: number;
          classification_method?: string;
          processed_at?: string;
          created_at?: string;
        };
      };
    };
  };
};