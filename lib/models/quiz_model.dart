class QuizModel {
  final String id;
  final String materiId;
  final String title;
  final String description;
  final List<QuestionModel> questions;
  final int passingScore; // minimum score to pass (percentage)
  final int timeLimit; // in minutes, 0 means no limit

  QuizModel({
    required this.id,
    required this.materiId,
    required this.title,
    required this.description,
    required this.questions,
    this.passingScore = 70,
    this.timeLimit = 0,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id'] as String,
      materiId: json['materiId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      questions: (json['questions'] as List<dynamic>)
          .map((e) => QuestionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      passingScore: json['passingScore'] as int? ?? 70,
      timeLimit: json['timeLimit'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'materiId': materiId,
      'title': title,
      'description': description,
      'questions': questions.map((e) => e.toJson()).toList(),
      'passingScore': passingScore,
      'timeLimit': timeLimit,
    };
  }
}

class QuestionModel {
  final String id;
  final String type; // 'multiple_choice', 'true_false', 'fill_blank'
  final String question;
  final String? codeSnippet;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;
  final int points;

  QuestionModel({
    required this.id,
    required this.type,
    required this.question,
    this.codeSnippet,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
    this.points = 10,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      type: json['type'] as String,
      question: json['question'] as String,
      codeSnippet: json['codeSnippet'] as String?,
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'] as int,
      explanation: json['explanation'] as String,
      points: json['points'] as int? ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'question': question,
      'codeSnippet': codeSnippet,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
      'explanation': explanation,
      'points': points,
    };
  }
}

class QuizResultModel {
  final String quizId;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int score; // percentage
  final int points;
  final bool passed;
  final DateTime completedAt;
  final List<AnswerModel> answers;

  QuizResultModel({
    required this.quizId,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.score,
    required this.points,
    required this.passed,
    required this.completedAt,
    required this.answers,
  });

  factory QuizResultModel.fromJson(Map<String, dynamic> json) {
    return QuizResultModel(
      quizId: json['quizId'] as String,
      totalQuestions: json['totalQuestions'] as int,
      correctAnswers: json['correctAnswers'] as int,
      wrongAnswers: json['wrongAnswers'] as int,
      score: json['score'] as int,
      points: json['points'] as int,
      passed: json['passed'] as bool,
      completedAt: DateTime.parse(json['completedAt'] as String),
      answers: (json['answers'] as List<dynamic>)
          .map((e) => AnswerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quizId': quizId,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'wrongAnswers': wrongAnswers,
      'score': score,
      'points': points,
      'passed': passed,
      'completedAt': completedAt.toIso8601String(),
      'answers': answers.map((e) => e.toJson()).toList(),
    };
  }
}

class AnswerModel {
  final String questionId;
  final int selectedAnswerIndex;
  final bool isCorrect;

  AnswerModel({
    required this.questionId,
    required this.selectedAnswerIndex,
    required this.isCorrect,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      questionId: json['questionId'] as String,
      selectedAnswerIndex: json['selectedAnswerIndex'] as int,
      isCorrect: json['isCorrect'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'selectedAnswerIndex': selectedAnswerIndex,
      'isCorrect': isCorrect,
    };
  }
}
