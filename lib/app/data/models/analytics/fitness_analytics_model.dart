class FitnessAnalyticsModel {
  final bool success;
  final String message;
  final List<FitnessTest> data;

  FitnessAnalyticsModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory FitnessAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return FitnessAnalyticsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => FitnessTest.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class FitnessTest {
  final String testName;
  final double average;

  FitnessTest({
    required this.testName,
    required this.average,
  });

  factory FitnessTest.fromJson(Map<String, dynamic> json) {
    return FitnessTest(
      testName: json['testName'] ?? '',
      average: (json['average'] ?? 0).toDouble(),
    );
  }
}
