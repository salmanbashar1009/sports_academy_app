import 'package:json_annotation/json_annotation.dart';

part 'edit_profile_request.g.dart';

/// Request model for editing user profile
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class EditProfileRequest {
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? location;     // Now a simple String to match backend ("city, country" format)
  final String? position;
  final int? age;             // Kept optional for future use (not present in current API response)
  final String? imageUrl;

  EditProfileRequest({
    this.firstName,
    this.lastName,
    this.phone,
    this.location,
    this.position,
    this.age,
    this.imageUrl,
  });

  factory EditProfileRequest.fromJson(Map<String, dynamic> json) =>
      _$EditProfileRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EditProfileRequestToJson(this);
}