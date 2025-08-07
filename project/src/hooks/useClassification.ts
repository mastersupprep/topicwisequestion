import { useState, useCallback } from 'react';
import { supabase } from '../lib/supabase';
import { geminiService } from '../services/geminiService';

interface ClassificationStats {
  totalQuestions: number;
  availableTopics: number;
  processed: number;
  successfullyClassified: number;
}

interface ClassificationProgress {
  isRunning: boolean;
  currentQuestion: number;
  totalQuestions: number;
  stats: ClassificationStats;
}

export function useClassification() {
  const [progress, setProgress] = useState<ClassificationProgress>({
    isRunning: false,
    currentQuestion: 0,
    totalQuestions: 0,
    stats: {
      totalQuestions: 0,
      availableTopics: 0,
      processed: 0,
      successfullyClassified: 0,
    },
  });

  const loadStats = useCallback(async (courseId: string) => {
    try {
      // Get total questions for course
      const { count: questionsCount } = await supabase
        .from('questions')
        .select('*', { count: 'exact', head: true })
        .eq('course_id', courseId);

      // Get available topics for course (through chapters)
      const { data: subjects } = await supabase
        .from('subjects')
        .select('id')
        .eq('course_id', courseId);

      const subjectIds = subjects?.map(s => s.id) || [];
      
      let topicsCount = 0;
      if (subjectIds.length > 0) {
        const { data: units } = await supabase
          .from('units')
          .select('id')
          .in('subject_id', subjectIds);

        const unitIds = units?.map(u => u.id) || [];
        
        if (unitIds.length > 0) {
          const { data: chapters } = await supabase
            .from('chapters')
            .select('id')
            .in('unit_id', unitIds);

          const chapterIds = chapters?.map(c => c.id) || [];
          
          if (chapterIds.length > 0) {
            const { count } = await supabase
              .from('topics')
              .select('*', { count: 'exact', head: true })
              .in('chapter_id', chapterIds);
            
            topicsCount = count || 0;
          }
        }
      }

      // Get processed questions count
      const { data: courseQuestions } = await supabase
        .from('questions')
        .select('id')
        .eq('course_id', courseId);

      const questionIds = courseQuestions?.map(q => q.id) || [];
      
      let processedCount = 0;
      if (questionIds.length > 0) {
        const { count } = await supabase
          .from('questions_topic_wise')
          .select('*', { count: 'exact', head: true })
          .in('question_id', questionIds);
        
        processedCount = count || 0;
      }

      // Get successfully classified (high confidence) count
      let successfulCount = 0;
      if (questionIds.length > 0) {
        const { count } = await supabase
          .from('questions_topic_wise')
          .select('*', { count: 'exact', head: true })
          .in('question_id', questionIds)
          .gte('confidence_score', 0.7);
        
        successfulCount = count || 0;
      }

      const newStats = {
        totalQuestions: questionsCount || 0,
        availableTopics: topicsCount,
        processed: processedCount,
        successfullyClassified: successfulCount,
      };

      setProgress(prev => ({
        ...prev,
        stats: newStats,
        totalQuestions: newStats.totalQuestions,
      }));

      return newStats;
    } catch (error) {
      console.error('Error loading stats:', error);
      return null;
    }
  }, []);

  const startClassification = useCallback(async (courseId: string) => {
    try {
      setProgress(prev => ({ ...prev, isRunning: true, currentQuestion: 0 }));

      // Get all questions for the course that aren't classified yet
      const { data: questions } = await supabase
        .from('questions')
        .select(`
          id, 
          question_statement, 
          options,
          questions_topic_wise!left(question_id)
        `)
        .eq('course_id', courseId)
        .is('questions_topic_wise.question_id', null);

      if (!questions || questions.length === 0) {
        alert('No unclassified questions found for this course');
        setProgress(prev => ({ ...prev, isRunning: false }));
        return;
      }

      // Get all topics for the course
      const { data: subjects } = await supabase
        .from('subjects')
        .select('id')
        .eq('course_id', courseId);

      const subjectIds = subjects?.map(s => s.id) || [];
      
      let topics: any[] = [];
      if (subjectIds.length > 0) {
        const { data: units } = await supabase
          .from('units')
          .select('id')
          .in('subject_id', subjectIds);

        const unitIds = units?.map(u => u.id) || [];
        
        if (unitIds.length > 0) {
          const { data: chapters } = await supabase
            .from('chapters')
            .select('id')
            .in('unit_id', unitIds);

          const chapterIds = chapters?.map(c => c.id) || [];
          
          if (chapterIds.length > 0) {
            const { data: topicsData } = await supabase
              .from('topics')
              .select('id, name, description')
              .in('chapter_id', chapterIds);
            
            topics = topicsData || [];
          }
        }
      }

      if (!topics || topics.length === 0) {
        alert('No topics found for this course');
        setProgress(prev => ({ ...prev, isRunning: false }));
        return;
      }

      // Start batch classification
      const classifications = await geminiService.batchClassifyQuestions(
        questions.map(q => ({
          id: q.id,
          question_text: q.question_statement,
          options: q.options,
        })),
        topics,
        (processed, total) => {
          setProgress(prev => ({
            ...prev,
            currentQuestion: processed,
            totalQuestions: total,
          }));
        }
      );

      // Save classifications to database
      const classificationsToInsert = classifications.map(c => ({
        question_id: c.questionId,
        topic_id: c.classification.topicId,
        confidence_score: c.classification.confidence,
        classification_method: 'gemini-ai',
      }));

      const { error } = await supabase
        .from('questions_topic_wise')
        .insert(classificationsToInsert);

      if (error) {
        throw error;
      }

      // Refresh stats
      await loadStats(courseId);

      alert(`Successfully classified ${classifications.length} questions!`);

    } catch (error) {
      console.error('Error during classification:', error);
      alert('Error during classification. Please try again.');
    } finally {
      setProgress(prev => ({ ...prev, isRunning: false }));
    }
  }, [loadStats]);

  const stopClassification = useCallback(() => {
    setProgress(prev => ({ ...prev, isRunning: false }));
  }, []);

  const resetClassification = useCallback(async (courseId: string) => {
    try {
      // Delete all classifications for this course
      const { data: questions } = await supabase
        .from('questions')
        .select('id')
        .eq('course_id', courseId);

      const questionIds = questions?.map(q => q.id) || [];

      if (questionIds.length > 0) {
        await supabase
          .from('questions_topic_wise')
          .delete()
          .in('question_id', questionIds);
      }

      // Refresh stats
      await loadStats(courseId);

      alert('Classification data reset successfully!');
    } catch (error) {
      console.error('Error resetting classification:', error);
      alert('Error resetting classification. Please try again.');
    }
  }, [loadStats]);

  return {
    progress,
    loadStats,
    startClassification,
    stopClassification,
    resetClassification,
  };
}