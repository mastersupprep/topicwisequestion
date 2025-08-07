/*
  # Insert Sample Data for Testing

  1. Sample Data
    - Insert sample exam, course, chapters, topics
    - Insert sample questions for testing
    - This will help test the classification system
*/

-- Insert sample exam
INSERT INTO exams (name, description) VALUES 
  ('Graduate Entrance Exam', 'Comprehensive entrance examination for graduate programs');

-- Insert sample courses (using exam_id from above)
INSERT INTO courses (exam_id, name, description) VALUES 
  ((SELECT id FROM exams WHERE name = 'Graduate Entrance Exam'), 'Masters in Data Science', 'Comprehensive data science curriculum covering ML, statistics, and programming'),
  ((SELECT id FROM exams WHERE name = 'Graduate Entrance Exam'), 'Masters in Computer Science', 'Advanced computer science topics including algorithms, systems, and theory');

-- Insert sample chapters for Data Science course
INSERT INTO chapters (course_id, name, description) VALUES 
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 'Statistics and Probability', 'Fundamental statistical concepts and probability theory'),
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 'Machine Learning', 'Core machine learning algorithms and techniques'),
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 'Data Analysis', 'Data preprocessing, visualization, and analysis techniques'),
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 'Programming for Data Science', 'Python, R, and SQL for data science applications');

-- Insert sample topics for Statistics and Probability chapter
INSERT INTO topics (chapter_id, name, description) VALUES 
  ((SELECT id FROM chapters WHERE name = 'Statistics and Probability'), 'Descriptive Statistics', 'Mean, median, mode, standard deviation, variance'),
  ((SELECT id FROM chapters WHERE name = 'Statistics and Probability'), 'Probability Distributions', 'Normal, binomial, Poisson, and other distributions'),
  ((SELECT id FROM chapters WHERE name = 'Statistics and Probability'), 'Hypothesis Testing', 'T-tests, chi-square tests, ANOVA'),
  ((SELECT id FROM chapters WHERE name = 'Statistics and Probability'), 'Regression Analysis', 'Linear and multiple regression techniques');

-- Insert sample topics for Machine Learning chapter
INSERT INTO topics (chapter_id, name, description) VALUES 
  ((SELECT id FROM chapters WHERE name = 'Machine Learning'), 'Supervised Learning', 'Classification and regression algorithms'),
  ((SELECT id FROM chapters WHERE name = 'Machine Learning'), 'Unsupervised Learning', 'Clustering and dimensionality reduction'),
  ((SELECT id FROM chapters WHERE name = 'Machine Learning'), 'Deep Learning', 'Neural networks and deep learning architectures'),
  ((SELECT id FROM chapters WHERE name = 'Machine Learning'), 'Model Evaluation', 'Cross-validation, metrics, and model selection');

-- Insert more topics for other chapters
INSERT INTO topics (chapter_id, name, description) VALUES 
  ((SELECT id FROM chapters WHERE name = 'Data Analysis'), 'Data Cleaning', 'Handling missing values and outliers'),
  ((SELECT id FROM chapters WHERE name = 'Data Analysis'), 'Data Visualization', 'Charts, plots, and visualization techniques'),
  ((SELECT id FROM chapters WHERE name = 'Data Analysis'), 'Exploratory Data Analysis', 'Statistical exploration of datasets'),
  ((SELECT id FROM chapters WHERE name = 'Programming for Data Science'), 'Python Programming', 'Python syntax and libraries for data science'),
  ((SELECT id FROM chapters WHERE name = 'Programming for Data Science'), 'SQL Databases', 'Database querying and management'),
  ((SELECT id FROM chapters WHERE name = 'Programming for Data Science'), 'R Programming', 'Statistical computing with R');

-- Insert sample questions for Data Science course
INSERT INTO questions (course_id, question_text, options, correct_answer, difficulty_level) VALUES 
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'What is the mean of the dataset [2, 4, 6, 8, 10]?', 
   '["4", "5", "6", "7"]', 
   '6', 
   'easy'),
  
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which of the following is NOT a supervised learning algorithm?', 
   '["Linear Regression", "K-Means Clustering", "Decision Trees", "Support Vector Machines"]', 
   'K-Means Clustering', 
   'medium'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'In hypothesis testing, what does a p-value represent?', 
   '["The probability of the null hypothesis being true", "The probability of observing the data given the null hypothesis is true", "The significance level", "The confidence interval"]', 
   'The probability of observing the data given the null hypothesis is true', 
   'hard'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which Python library is primarily used for data manipulation?', 
   '["NumPy", "Pandas", "Matplotlib", "Scikit-learn"]', 
   'Pandas', 
   'easy'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'What is the purpose of cross-validation in machine learning?', 
   '["To increase model complexity", "To evaluate model performance and prevent overfitting", "To reduce training time", "To increase dataset size"]', 
   'To evaluate model performance and prevent overfitting', 
   'medium');

-- Add more sample questions to reach 20 total
INSERT INTO questions (course_id, question_text, options, correct_answer, difficulty_level) VALUES 
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which measure of central tendency is most affected by outliers?', 
   '["Mean", "Median", "Mode", "Range"]', 
   'Mean', 
   'easy'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'In a normal distribution, what percentage of data falls within 2 standard deviations?', 
   '["68%", "95%", "99%", "99.7%"]', 
   '95%', 
   'medium'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which of the following is a dimensionality reduction technique?', 
   '["K-Means", "PCA", "Random Forest", "Logistic Regression"]', 
   'PCA', 
   'medium'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'What does SQL stand for?', 
   '["Structured Query Language", "Standard Query Language", "Sequential Query Language", "Simple Query Language"]', 
   'Structured Query Language', 
   'easy'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which activation function is commonly used in hidden layers of neural networks?', 
   '["Sigmoid", "ReLU", "Tanh", "Softmax"]', 
   'ReLU', 
   'medium');

-- Add 10 more questions to reach 20 total
INSERT INTO questions (course_id, question_text, options, correct_answer, difficulty_level) VALUES 
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'What is the main purpose of regularization in machine learning?', 
   '["To increase model complexity", "To prevent overfitting", "To speed up training", "To increase accuracy"]', 
   'To prevent overfitting', 
   'medium'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which chart type is best for showing correlation between two continuous variables?', 
   '["Bar chart", "Pie chart", "Scatter plot", "Histogram"]', 
   'Scatter plot', 
   'easy'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'What is the bias-variance tradeoff in machine learning?', 
   '["A method to reduce overfitting", "A balance between model simplicity and complexity", "A technique for feature selection", "A way to evaluate model performance"]', 
   'A balance between model simplicity and complexity', 
   'hard'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which of the following is NOT a type of missing data?', 
   '["MCAR (Missing Completely at Random)", "MAR (Missing at Random)", "MNAR (Missing Not at Random)", "MDR (Missing Data Reduction)"]', 
   'MDR (Missing Data Reduction)', 
   'medium'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'What is the purpose of feature scaling in machine learning?', 
   '["To reduce the number of features", "To normalize features to similar ranges", "To increase model accuracy", "To prevent overfitting"]', 
   'To normalize features to similar ranges', 
   'medium'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which ensemble method combines multiple weak learners sequentially?', 
   '["Bagging", "Boosting", "Stacking", "Voting"]', 
   'Boosting', 
   'medium'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'What is the main advantage of using ROC curves for model evaluation?', 
   '["They work well with imbalanced datasets", "They are threshold-independent", "They are easy to compute", "They always give high scores"]', 
   'They are threshold-independent', 
   'hard'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which data structure is most efficient for implementing a decision tree?', 
   '["Array", "Linked List", "Tree", "Hash Table"]', 
   'Tree', 
   'easy'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'What is the difference between Type I and Type II errors?', 
   '["Type I is false positive, Type II is false negative", "Type I is false negative, Type II is false positive", "Type I is systematic error, Type II is random error", "There is no difference"]', 
   'Type I is false positive, Type II is false negative', 
   'medium'),
   
  ((SELECT id FROM courses WHERE name = 'Masters in Data Science'), 
   'Which metric is most appropriate for evaluating a highly imbalanced classification problem?', 
   '["Accuracy", "Precision", "Recall", "F1-Score"]', 
   'F1-Score', 
   'hard');