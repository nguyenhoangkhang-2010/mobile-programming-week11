class Result {
  final int resultID;
  final int userID;
  final String subjectName;
  final String subjectCode;
  final String semester;
  final String academicYear;
  final double processScore;
  final double examScore;
  final String finalGrade;

  Result({
    required this.resultID,
    required this.userID,
    required this.subjectName,
    required this.subjectCode,
    required this.semester,
    required this.academicYear,
    required this.processScore,
    required this.examScore,
    required this.finalGrade,
  });

  factory Result.fromJson(Map<String, dynamic> json) {
    return Result(
      resultID: json['resultID'] ?? 0,
      userID: json['userID'] ?? 0,
      subjectName: json['subjectName'] ?? '',
      subjectCode: json['subjectCode'] ?? '',
      semester: json['semester'] ?? '',
      academicYear: json['academicYear'] ?? '',
      
      processScore: (json['processScore'] ?? 0).toDouble(),
      examScore: (json['examScore'] ?? 0).toDouble(),
      
      finalGrade: json['finalGrade'] ?? '',
    );
  }
}