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
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      gender: json['gender']?.toString() ?? 'Male',
      universityEmail: json['university_email']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      academicLevel: json['academic_level']?.toString() ?? '1',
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
