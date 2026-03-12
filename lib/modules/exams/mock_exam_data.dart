import 'package:car_services_i/modules/exams/hw_model.dart';

class MockExamData {
  static HomeWorkSolve getMockExam() {
    return HomeWorkSolve(
      homeworkID: 101,
      subject: 'English Literature',
      details: 'Midterm Evaluation Covering Chapters 1-5',
      creationDate: DateTime.now().toIso8601String(),
      homeworkMark: 50.0,
      questions: [
        // 1 - Yes/No Question
        Question(
          questionID: 1,
          questionText: 'Is Paris the capital of France?',
          questionType: 1, // Yes/No
          mark: 5.0,
          options: [
            QuestionOption(
              optionID: 101,
              text: 'Yes',
              isCorrect: true,
              isSelected: false,
            ),
            QuestionOption(
              optionID: 102,
              text: 'No',
              isCorrect: false,
              isSelected: false,
            ),
          ],
        ),

        // 2 - Multiple Choice Question
        Question(
          questionID: 2,
          questionText:
              'Which of the following planets is known as the Red Planet?',
          questionType: 2, // Multiple Choice
          mark: 10.0,
          options: [
            QuestionOption(
              optionID: 201,
              text: 'Earth',
              isCorrect: false,
              isSelected: false,
            ),
            QuestionOption(
              optionID: 202,
              text: 'Mars',
              isCorrect: true,
              isSelected: false,
            ),
            QuestionOption(
              optionID: 203,
              text: 'Jupiter',
              isCorrect: false,
              isSelected: false,
            ),
            QuestionOption(
              optionID: 204,
              text: 'Saturn',
              isCorrect: false,
              isSelected: false,
            ),
          ],
        ),

        // 3 - Matching Question
        Question(
          questionID: 3,
          questionText: 'Match the countries with their respective capitals.',
          questionType: 3, // Matching
          mark: 10.0,
          matchItems: [
            MatchItem(
              itemID: 301,
              leftSideText: 'Japan',
              rightSideText: 'Tokyo',
              studentMatchedText: '',
            ),
            MatchItem(
              itemID: 302,
              leftSideText: 'Italy',
              rightSideText: 'Rome',
              studentMatchedText: '',
            ),
            MatchItem(
              itemID: 303,
              leftSideText: 'Canada',
              rightSideText: 'Ottawa',
              studentMatchedText: '',
            ),
          ],
        ),

        // 4 - Fill Blank Question
        Question(
          questionID: 4,
          questionText: 'The chemical symbol for water is _____.',
          questionType: 4, // Fill Blank
          mark: 5.0,
          studentAnswer: '', // User will input "H2O"
        ),

        // 5 - Essay Question
        Question(
          questionID: 5,
          questionText:
              'Explain the impact of the Industrial Revolution on modern society.',
          questionType: 5, // Essay
          mark: 10.0,
          studentAnswer: '', // User will type a paragraph here
        ),

        // 6 - Passage Sub Question
        Question(
          questionID: 6,
          questionText:
              'Read the following passage and answer the questions below.',
          passageText:
              'Photosynthesis is a process used by plants and other organisms to convert light energy into chemical energy that, through cellular respiration, can later be released to fuel the organism\'s activities.',
          questionType: 6, // Passage Sub Question
          mark: 10.0,
          subQuestions: [
            Question(
              questionID: 61,
              questionText:
                  'What type of energy is converted during photosynthesis?',
              questionType: 2, // Multiple Choice Sub-Question
              mark: 5.0,
              options: [
                QuestionOption(
                  optionID: 611,
                  text: 'Kinetic Energy',
                  isCorrect: false,
                  isSelected: false,
                ),
                QuestionOption(
                  optionID: 612,
                  text: 'Light Energy',
                  isCorrect: true,
                  isSelected: false,
                ),
              ],
            ),
            Question(
              questionID: 62,
              questionText:
                  'The energy converted can later be released to fuel organism activities. (True/False)',
              questionType: 1, // Yes/No Sub-Question
              mark: 5.0,
              options: [
                QuestionOption(
                  optionID: 621,
                  text: 'True',
                  isCorrect: true,
                  isSelected: false,
                ),
                QuestionOption(
                  optionID: 622,
                  text: 'False',
                  isCorrect: false,
                  isSelected: false,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
