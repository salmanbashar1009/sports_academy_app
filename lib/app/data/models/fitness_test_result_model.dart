class FitnessTestResultResponse {
  final bool success;
  final String message;
  final List<FitnessDiscipline> data;

  FitnessTestResultResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory FitnessTestResultResponse.fromJson(Map<String, dynamic> json) {
    return FitnessTestResultResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (e) => FitnessDiscipline.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }
}

class FitnessDiscipline {
  final String discipline;
  final List<FitnessTest> tests;

  FitnessDiscipline({required this.discipline, required this.tests});

  factory FitnessDiscipline.fromJson(Map<String, dynamic> json) {
    return FitnessDiscipline(
      discipline: json['discipline'] ?? '',
      tests:
          (json['tests'] as List<dynamic>?)
              ?.map((e) => FitnessTest.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class FitnessTest {
  final String id;
  final String testName;
  final double score;
  final DateTime date;
  final String? note;
  final double? change; // Performance change percentage

  FitnessTest({
    required this.id,
    required this.testName,
    required this.score,
    required this.date,
    this.note,
    this.change,
  });

  factory FitnessTest.fromJson(Map<String, dynamic> json) {
    final dateStr = json['date'] as String?;
    DateTime parsedDate = DateTime.now();
    if (dateStr != null) {
      try {
        parsedDate = DateTime.parse(dateStr);
      } catch (e) {
        // Use current date if parsing fails
      }
    }

    return FitnessTest(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      testName: json['testName'] ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      date: parsedDate,
      note: json['note'],
      change: (json['change'] as num?)?.toDouble(),
    );
  }

  String get formattedDate {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String get changePercentage {
    if (change == null) return 'N/A';
    return '${change?.toStringAsFixed(2)}%';
  }
}
