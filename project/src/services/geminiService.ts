const GEMINI_API_KEY = 'AIzaSyBGs6lGKZbq9WhuqYH2O9rh6QHWARQMPOQ';
const GEMINI_API_URL = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

interface Topic {
  id: string;
  name: string;
  description: string | null;
}

interface ClassificationResult {
  topicId: string;
  confidence: number;
  reasoning: string;
}

export class GeminiService {
  private async callGeminiAPI(prompt: string): Promise<any> {
    try {
      const response = await fetch(`${GEMINI_API_URL}?key=${GEMINI_API_KEY}`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          contents: [{
            parts: [{
              text: prompt
            }]
          }]
        })
      });

      if (!response.ok) {
        throw new Error(`Gemini API error: ${response.status}`);
      }

      const data = await response.json();
      return data.candidates[0]?.content?.parts[0]?.text || '';
    } catch (error) {
      console.error('Error calling Gemini API:', error);
      throw error;
    }
  }

  async classifyQuestion(
    questionText: string, 
    options: any, 
    topics: Topic[]
  ): Promise<ClassificationResult> {
    const topicsList = topics.map(t => `- ${t.name}: ${t.description || 'No description'}`).join('\n');
    
    const prompt = `You are an AI assistant that classifies educational questions into appropriate topics.

Question: "${questionText}"
Options: ${JSON.stringify(options)}

Available Topics:
${topicsList}

Please analyze this question and determine which topic it belongs to. Consider:
1. The main concept being tested
2. The knowledge domain required
3. The specific skills needed to answer

Respond in the following JSON format:
{
  "topicName": "exact topic name from the list above",
  "confidence": 0.95,
  "reasoning": "Brief explanation of why this topic was chosen"
}

Only respond with valid JSON. Choose the most appropriate topic from the list provided.`;

    try {
      const response = await this.callGeminiAPI(prompt);
      
      // Extract JSON from response
      const jsonMatch = response.match(/\{[\s\S]*\}/);
      if (!jsonMatch) {
        throw new Error('No valid JSON response from Gemini');
      }
      
      const result = JSON.parse(jsonMatch[0]);
      
      // Find the topic ID by name
      const matchingTopic = topics.find(t => t.name === result.topicName);
      if (!matchingTopic) {
        throw new Error(`Topic "${result.topicName}" not found in available topics`);
      }
      
      return {
        topicId: matchingTopic.id,
        confidence: result.confidence || 0.8,
        reasoning: result.reasoning || 'AI classification'
      };
    } catch (error) {
      console.error('Error classifying question:', error);
      // Fallback to first topic with low confidence
      return {
        topicId: topics[0]?.id || '',
        confidence: 0.3,
        reasoning: 'Fallback classification due to error'
      };
    }
  }

  async batchClassifyQuestions(
    questions: Array<{id: string, question_text: string, options: any}>,
    topics: Topic[],
    onProgress?: (processed: number, total: number) => void
  ): Promise<Array<{questionId: string, classification: ClassificationResult}>> {
    const results = [];
    
    for (let i = 0; i < questions.length; i++) {
      const question = questions[i];
      
      try {
        const classification = await this.classifyQuestion(
          question.question_text,
          question.options,
          topics
        );
        
        results.push({
          questionId: question.id,
          classification
        });
        
        // Update progress
        if (onProgress) {
          onProgress(i + 1, questions.length);
        }
        
        // Add small delay to avoid rate limiting
        await new Promise(resolve => setTimeout(resolve, 100));
        
      } catch (error) {
        console.error(`Error classifying question ${question.id}:`, error);
        
        // Add fallback result
        results.push({
          questionId: question.id,
          classification: {
            topicId: topics[0]?.id || '',
            confidence: 0.1,
            reasoning: 'Error in classification'
          }
        });
      }
    }
    
    return results;
  }
}

export const geminiService = new GeminiService();