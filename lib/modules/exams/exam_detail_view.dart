import 'package:car_services_i/modules/exams/hw_model.dart';
import 'package:car_services_i/modules/exams/hw_controller.dart';
import 'package:car_services_i/services_utils/translation_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExamDetailView extends StatefulWidget {
  final HomeWorkSolve exam;
  final HwController controller;

  const ExamDetailView({Key? key, required this.exam, required this.controller})
    : super(key: key);

  @override
  _ExamDetailViewState createState() => _ExamDetailViewState();
}

class _ExamDetailViewState extends State<ExamDetailView> {
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TranslationService().isLocaleArabic()
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.exam.subject ?? 'Exam Details'),
          backgroundColor: Colors.blue.shade700,
        ),
        body: widget.exam.questions == null || widget.exam.questions!.isEmpty
            ? Center(child: Text('No questions found.'))
            : ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: widget.exam.questions!.length,
                itemBuilder: (context, index) {
                  final question = widget.exam.questions![index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: _buildQuestionWidget(question, index + 1),
                    ),
                  );
                },
              ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.all(16),
          color: Colors.white,
          child: ElevatedButton(
            onPressed: () {
              widget.controller.saveResults(widget.exam);
              Get.back(); // Go back to the exams list after saving
            },
            child: Text('Save Results', style: TextStyle(fontSize: 18)),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionWidget(
    Question question,
    int questionNumber, {
    bool isSubQuestion = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isSubQuestion)
              Text(
                'Q$questionNumber. ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            Expanded(
              child: Text(
                question.questionText ?? '',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSubQuestion
                      ? FontWeight.normal
                      : FontWeight.w600,
                ),
              ),
            ),
            if (question.mark != null)
              Container(
                margin: EdgeInsets.only(left: 8),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${question.mark} pts',
                  style: TextStyle(color: Colors.blue.shade700, fontSize: 12),
                ),
              ),
          ],
        ),
        SizedBox(height: 12),
        _buildQuestionInput(question),
      ],
    );
  }

  Widget _buildQuestionInput(Question question) {
    if (question.questionType == null) return Text('Unknown Question Type');

    switch (question.questionType) {
      case 1: // Yes/No
      case 2: // Multiple Choice
        return _buildOptionsWidget(question);
      case 3: // Matching
        return _buildMatchingWidget(question);
      case 4: // Fill Blank
        return TextFormField(
          initialValue: question.studentAnswer,
          onChanged: (val) {
            setState(() {
              question.studentAnswer = val;
            });
          },
          decoration: InputDecoration(
            hintText: 'Enter your answer',
            border: OutlineInputBorder(),
          ),
        );
      case 5: // Essay
        return TextFormField(
          initialValue: question.studentAnswer,
          maxLines: 4,
          onChanged: (val) {
            setState(() {
              question.studentAnswer = val;
            });
          },
          decoration: InputDecoration(
            hintText: 'Write your answer here...',
            border: OutlineInputBorder(),
          ),
        );
      case 6: // Passage Sub Question
        return _buildPassageWidget(question);
      default:
        return Text('Unsupported question type ${question.questionType}');
    }
  }

  Widget _buildOptionsWidget(Question question) {
    if (question.options == null || question.options!.isEmpty)
      return SizedBox.shrink();

    return Column(
      children: question.options!.map((option) {
        return RadioListTile<int>(
          title: Text(option.text ?? ''),
          value: option.optionID ?? 0,
          groupValue: question.options!
              .firstWhereOrNull((o) => o.isSelected == true)
              ?.optionID,
          onChanged: (val) {
            setState(() {
              // Deselect all
              for (var o in question.options!) o.isSelected = false;
              // Select chosen
              option.isSelected = true;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildMatchingWidget(Question question) {
    if (question.matchItems == null || question.matchItems!.isEmpty)
      return SizedBox.shrink();

    // Extract all right side texts as choices
    List<String> rightChoices = question.matchItems!
        .map((item) => item.rightSideText ?? '')
        .toList();
    // Shuffle them so they aren't directly next to their answer
    rightChoices.shuffle();

    return Column(
      children: question.matchItems!.map((item) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Expanded(flex: 3, child: Text(item.leftSideText ?? '')),
              SizedBox(width: 16),
              Expanded(
                flex: 4,
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(border: OutlineInputBorder()),
                  value: rightChoices.contains(item.studentMatchedText)
                      ? item.studentMatchedText
                      : null,
                  hint: Text('Select match'),
                  items: rightChoices.map((choice) {
                    return DropdownMenuItem<String>(
                      value: choice,
                      child: Text(choice),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      item.studentMatchedText = val;
                    });
                  },
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPassageWidget(Question question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            question.passageText ?? 'No Passage Text',
            style: TextStyle(fontStyle: FontStyle.italic, height: 1.5),
          ),
        ),
        SizedBox(height: 16),
        if (question.subQuestions != null && question.subQuestions!.isNotEmpty)
          ...question.subQuestions!.asMap().entries.map((entry) {
            final int subIndex = entry.key;
            final Question subQ = entry.value;
            return Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 12.0),
              child: _buildQuestionWidget(
                subQ,
                subIndex + 1,
                isSubQuestion: true,
              ),
            );
          }).toList(),
      ],
    );
  }
}
