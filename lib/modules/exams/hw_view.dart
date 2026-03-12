import 'package:car_services_i/modules/exams/hw_controller.dart';
import 'package:car_services_i/modules/exams/exam_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HwView extends StatelessWidget {
  final HwController controller = Get.put(HwController());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exams & Homework',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 20),
          Expanded(
            child: Obx(() {
              if (controller.availableExams.isEmpty) {
                return Center(child: Text('No exams available at the moment.'));
              }

              return ListView.builder(
                itemCount: controller.availableExams.length,
                itemBuilder: (context, index) {
                  final exam = controller.availableExams[index];
                  return Card(
                    elevation: 2,
                    margin: EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Icon(
                          Icons.assignment,
                          color: Colors.blue.shade700,
                        ),
                      ),
                      title: Text(
                        exam.subject ?? 'Unknown Subject',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 8),
                          Text(exam.details ?? 'No Details'),
                          SizedBox(height: 4),
                          Text(
                            'Questions: ${exam.questions?.length ?? 0} | Total Marks: ${exam.homeworkMark ?? 0}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: () {
                          // Navigate to detail view and pass the exam
                          Get.to(
                            () => ExamDetailView(
                              exam: exam,
                              controller: controller,
                            ),
                          );
                        },
                        child: Text('Start Exam'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
