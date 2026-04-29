class UserModel {
  final String id;
  final String fullName;
  final String gender;
  final String universityEmail;
  final String studentId;
  final String academicLevel;
  final String? profilePhoto;

  UserModel({
    required this.id,
    required this.fullName,
    required this.gender,
    required this.universityEmail,
    required this.studentId,
    required this.academicLevel,
    this.profilePhoto,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      fullName: json['full_name'],
      gender: json['gender'],
      universityEmail: json['university_email'],
      studentId: json['student_id'],
      academicLevel: json['academic_level'].toString(),
      profilePhoto: json['profile_photo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'gender': gender,
      'university_email': universityEmail,
      'student_id': studentId,
      'academic_level': academicLevel,
      'profile_photo': profilePhoto,
    };
  }
}