class HomeWorkSolve {
  int? homeworkID;
  int? homeworkDetailsID;
  String? subject;
  String? details;
  String? creationDate;
  bool? deleted;
  String? publishingDate;
  int? teacherID;
  int? schoolDivisionGradeSubjectID;
  int? gradeID;
  int? count;
  double? studentMark;
  String? note;
  String? englishGradeName;
  String? arabicGradeName;
  int? sendStatus;
  String? expireDate;
  int? sectionID;
  String? arabicSectionNumber;
  String? sectionNumber;
  int? educationalYearID;
  int? semesterID;
  int? syllabusID;
  int? countQuestions;
  int? pendingCounts;
  int? sentCount;
  int? homeworkTypeID;
  String? rejectedReason;
  String? solveDetails;
  int? weeklyPlanScheduleID;
  double? homeworkMark;
  List<Attachments>? attachments;
  List<Question>? questions;
  // bool? isformative;

  HomeWorkSolve({
    this.homeworkID,
    this.homeworkDetailsID,
    this.subject,
    this.details,
    this.creationDate,
    this.deleted,
    this.publishingDate,
    this.teacherID,
    this.schoolDivisionGradeSubjectID,
    this.gradeID,
    this.count,
    this.studentMark,
    this.note,
    this.englishGradeName,
    this.arabicGradeName,
    this.sendStatus,
    this.expireDate,
    this.sectionID,
    this.arabicSectionNumber,
    this.sectionNumber,
    this.educationalYearID,
    this.semesterID,
    this.syllabusID,
    this.countQuestions,
    this.pendingCounts,
    this.sentCount,
    this.homeworkTypeID,
    this.rejectedReason,
    this.solveDetails,
    this.weeklyPlanScheduleID,
    this.homeworkMark,
    this.attachments,
    this.questions,
    // this.isformative
  });

  HomeWorkSolve fromJson(Map<String, dynamic> json) {
    return HomeWorkSolve(
      homeworkID: json['HomeworkID'],
      homeworkDetailsID: json['HomeworkDetailsID'],
      subject: json['Subject'],
      details: json['Details'],
      creationDate: json['creationDate'],
      deleted: json['deleted'],
      publishingDate: json['publishingDate'],
      teacherID: json['TeacherID'],
      schoolDivisionGradeSubjectID: json['SchoolDivisionGradeSubjectID'],
      gradeID: json['GradeID'],
      count: json['Count'],
      studentMark: json['StudentMark'],
      note: json['Note'],
      englishGradeName: json['EnglishGradeName'],
      arabicGradeName: json['ArabicGradeName'],
      sendStatus: json['SendStatus'],
      expireDate: json['ExpireDate'],
      sectionID: json['SectionID'],
      arabicSectionNumber: json['ArabicSectionNumber'],
      sectionNumber: json['SectionNumber'],
      educationalYearID: json['EducationalYearID'],
      semesterID: json['SemesterID'],
      syllabusID: json['SyllabusID'],
      countQuestions: json['CountQuestions'],
      pendingCounts: json['PendingCounts'],
      sentCount: json['SentCount'],
      homeworkTypeID: json['HomeworkTypeID'],
      rejectedReason: json['RejectedReason'],
      solveDetails: json['SolveDetails'],
      weeklyPlanScheduleID: json['WeeklyPlanScheduleID'],
      homeworkMark: json['HomeworkMark'],
      // attachments : (json['Attachments'] != null &&json['Attachments'] !=[])?
      // [json['Attachments'].forEach((v) {
      //   fromJson(v);
      // })]:[],
      questions: json['Questions'] != null
          ? (json['Questions'] as List)
                .map((v) => Question.fromJson(v))
                .toList()
          : null,
      // isformative: json['Isformative']
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['HomeworkID'] = this.homeworkID;
    data['HomeworkDetailsID'] = this.homeworkDetailsID;
    data['Subject'] = this.subject;
    data['Details'] = this.details;
    data['creationDate'] = this.creationDate;
    data['deleted'] = this.deleted;
    data['publishingDate'] = this.publishingDate;
    data['TeacherID'] = this.teacherID;
    data['SchoolDivisionGradeSubjectID'] = this.schoolDivisionGradeSubjectID;
    data['GradeID'] = this.gradeID;
    data['Count'] = this.count;
    data['StudentMark'] = this.studentMark;
    data['Note'] = this.note;
    data['EnglishGradeName'] = this.englishGradeName;
    data['ArabicGradeName'] = this.arabicGradeName;
    data['SendStatus'] = this.sendStatus;
    data['ExpireDate'] = this.expireDate;
    data['SectionID'] = this.sectionID;
    data['ArabicSectionNumber'] = this.arabicSectionNumber;
    data['SectionNumber'] = this.sectionNumber;
    data['EducationalYearID'] = this.educationalYearID;
    data['SemesterID'] = this.semesterID;
    data['SyllabusID'] = this.syllabusID;
    data['CountQuestions'] = this.countQuestions;
    data['PendingCounts'] = this.pendingCounts;
    data['SentCount'] = this.sentCount;
    data['HomeworkTypeID'] = this.homeworkTypeID;
    data['RejectedReason'] = this.rejectedReason;
    data['SolveDetails'] = this.solveDetails;
    data['WeeklyPlanScheduleID'] = this.weeklyPlanScheduleID;
    data['HomeworkMark'] = this.homeworkMark;
    if (this.attachments != null) {
      data['Attachments'] = this.attachments!.map((v) => v.toJson()).toList();
    }
    if (this.questions != null) {
      data['Questions'] = this.questions!.map((v) => v.toJson()).toList();
    }
    // data['Isformative'] = this.isformative;
    return data;
  }
}

class Attachments {
  String? iD;
  String? filePath;
  int? moduleID;
  int? moduleTypeID;
  String? creationDate;
  bool? isDeleted;
  int? groupID;
  int? creatorID;
  String? fileName;
  String? postedFileName;

  Attachments({
    this.iD,
    this.filePath,
    this.moduleID,
    this.moduleTypeID,
    this.creationDate,
    this.isDeleted,
    this.groupID,
    this.creatorID,
    this.fileName,
    this.postedFileName,
  });

  Attachments fromJson(Map<String, dynamic> json) {
    return Attachments(
      iD: json['ID'],
      filePath: json['FilePath'],
      moduleID: json['ModuleID'],
      moduleTypeID: json['ModuleTypeID'],
      creationDate: json['CreationDate'],
      isDeleted: json['isDeleted'],
      groupID: json['GroupID'],
      creatorID: json['CreatorID'],
      fileName: json['FileName'],
      postedFileName: json['PostedFileName'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ID'] = this.iD;
    data['FilePath'] = this.filePath;
    data['ModuleID'] = this.moduleID;
    data['ModuleTypeID'] = this.moduleTypeID;
    data['CreationDate'] = this.creationDate;
    data['isDeleted'] = this.isDeleted;
    data['GroupID'] = this.groupID;
    data['CreatorID'] = this.creatorID;
    data['FileName'] = this.fileName;
    data['PostedFileName'] = this.postedFileName;
    return data;
  }
}

class Question {
  int? questionID;
  String? questionText;
  int?
  questionType; // 1: Yes/No, 2: Multiple Choice, 3: Matching, 4: Fill Blank, 5: Essay, 6: Passage Sub Question
  double? mark;

  // For student's answer (Fill Blank, Essay, Yes/No, etc.)
  String? studentAnswer;

  // For Yes/No & Multiple Choice options
  List<QuestionOption>? options;

  // For Matching questions
  List<MatchItem>? matchItems;

  // For Passage Sub questions
  String? passageText;
  List<Question>? subQuestions;

  Question({
    this.questionID,
    this.questionText,
    this.questionType,
    this.mark,
    this.studentAnswer,
    this.options,
    this.matchItems,
    this.passageText,
    this.subQuestions,
  });

  Question.fromJson(Map<String, dynamic> json) {
    questionID = json['QuestionID'];
    questionText = json['QuestionText'];
    questionType = json['QuestionType'];
    mark = json['Mark'] != null
        ? double.tryParse(json['Mark'].toString())
        : null;
    studentAnswer = json['StudentAnswer'];
    passageText = json['PassageText'];

    if (json['Options'] != null) {
      options = <QuestionOption>[];
      json['Options'].forEach((v) {
        options!.add(QuestionOption.fromJson(v));
      });
    }
    if (json['MatchItems'] != null) {
      matchItems = <MatchItem>[];
      json['MatchItems'].forEach((v) {
        matchItems!.add(MatchItem.fromJson(v));
      });
    }
    if (json['SubQuestions'] != null) {
      subQuestions = <Question>[];
      json['SubQuestions'].forEach((v) {
        subQuestions!.add(Question.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['QuestionID'] = this.questionID;
    data['QuestionText'] = this.questionText;
    data['QuestionType'] = this.questionType;
    data['Mark'] = this.mark;
    data['StudentAnswer'] = this.studentAnswer;
    data['PassageText'] = this.passageText;

    if (this.options != null) {
      data['Options'] = this.options!.map((v) => v.toJson()).toList();
    }
    if (this.matchItems != null) {
      data['MatchItems'] = this.matchItems!.map((v) => v.toJson()).toList();
    }
    if (this.subQuestions != null) {
      data['SubQuestions'] = this.subQuestions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class QuestionOption {
  int? optionID;
  String? text;
  bool? isCorrect;
  bool? isSelected;

  QuestionOption({this.optionID, this.text, this.isCorrect, this.isSelected});

  QuestionOption.fromJson(Map<String, dynamic> json) {
    optionID = json['OptionID'];
    text = json['Text'];
    isCorrect = json['IsCorrect'];
    isSelected = json['IsSelected'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['OptionID'] = this.optionID;
    data['Text'] = this.text;
    data['IsCorrect'] = this.isCorrect;
    data['IsSelected'] = this.isSelected;
    return data;
  }
}

class MatchItem {
  int? itemID;
  String? leftSideText;
  String? rightSideText;
  String? studentMatchedText;

  MatchItem({
    this.itemID,
    this.leftSideText,
    this.rightSideText,
    this.studentMatchedText,
  });

  MatchItem.fromJson(Map<String, dynamic> json) {
    itemID = json['ItemID'];
    leftSideText = json['LeftSideText'];
    rightSideText = json['RightSideText'];
    studentMatchedText = json['StudentMatchedText'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ItemID'] = this.itemID;
    data['LeftSideText'] = this.leftSideText;
    data['RightSideText'] = this.rightSideText;
    data['StudentMatchedText'] = this.studentMatchedText;
    return data;
  }
}
