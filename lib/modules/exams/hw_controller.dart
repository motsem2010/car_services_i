import 'package:car_services_i/modules/exams/hw_model.dart';
import 'package:car_services_i/modules/exams/mock_exam_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HwController extends GetxController {
  // A list of available exams, representing what the student can see in the main tab.
  var availableExams = <HomeWorkSolve>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadExams();
  }

  void loadExams() {
    // Simulating an API call fetching exams
    availableExams.add(MockExamData.getMockExam());
  }

  void saveResults(HomeWorkSolve exam) {
    double totalScore = 0.0;
    double maxScore = 0.0;

    // Simulate grading the exam
    if (exam.questions != null) {
      for (var question in exam.questions!) {
        maxScore += question.mark ?? 0.0;
        totalScore += _gradeQuestion(question);
      }
    }

    exam.studentMark = totalScore;
    exam.homeworkMark = maxScore;

    Get.snackbar(
      'Exam Saved',
      'You scored $totalScore out of $maxScore\n(Check console for details)',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withOpacity(0.1),
      colorText: Colors.green,
      duration: Duration(seconds: 4),
    );

    print('--- EXAM RESULTS SAVED ---');
    print('Total Score: $totalScore / $maxScore');
    print('Student Answers JSON payload:');
    print(exam.toJson());
  }

  double _gradeQuestion(Question question) {
    double score = 0.0;
    double qMark = question.mark ?? 0.0;

    switch (question.questionType) {
      case 1: // Yes/No
      case 2: // Multiple Choice
        if (question.options != null) {
          final correctOption = question.options!.firstWhereOrNull(
            (o) => o.isCorrect == true,
          );
          final selectedOption = question.options!.firstWhereOrNull(
            (o) => o.isSelected == true,
          );
          if (correctOption != null &&
              selectedOption != null &&
              correctOption.optionID == selectedOption.optionID) {
            score = qMark;
          }
        }
        break;
      case 3: // Matching
        if (question.matchItems != null && question.matchItems!.isNotEmpty) {
          double pointPerMatch = qMark / question.matchItems!.length;
          for (var item in question.matchItems!) {
            if (item.rightSideText == item.studentMatchedText) {
              // Assuming exact match means correct
              score += pointPerMatch;
            }
          }
        }
        break;
      case 4: // Fill Blank
      case 5: // Essay
        // Auto-grading text is complex, so we'll just give partial random credit or zero for demo if empty
        if (question.studentAnswer != null &&
            question.studentAnswer!.trim().isNotEmpty) {
          score = qMark; // Full credit just for answering in mock
        }
        break;
      case 6: // Passage Sub-Questions
        if (question.subQuestions != null) {
          double subTotal = 0.0;
          for (var subQ in question.subQuestions!) {
            subTotal += _gradeQuestion(subQ);
          }
          score =
              subTotal; // In a real scenario, the main passage might not have marks itself, or marks are divided
        }
        break;
    }
    return score;
  }
}
