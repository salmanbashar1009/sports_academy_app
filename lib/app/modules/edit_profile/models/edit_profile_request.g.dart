// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_profile_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditProfileRequest _$EditProfileRequestFromJson(Map<String, dynamic> json) =>
    EditProfileRequest(
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phone: json['phone'] as String?,
      location: json['location'] as String?,
      position: json['position'] as String?,
      age: (json['age'] as num?)?.toInt(),
      imageUrl: json['image_url'] as String?,
    );

Map<String, dynamic> _$EditProfileRequestToJson(EditProfileRequest instance) {
  final val = <String, dynamic>{};
  if (instance.firstName != null) {
    val['first_name'] = instance.firstName;
  }
  if (instance.lastName != null) {
    val['last_name'] = instance.lastName;
  }
  if (instance.phone != null) {
    val['phone'] = instance.phone;
  }
  if (instance.location != null) {
    val['location'] = instance.location;
  }
  if (instance.position != null) {
    val['position'] = instance.position;
  }
  if (instance.age != null) {
    val['age'] = instance.age;
  }
  if (instance.imageUrl != null) {
    val['image_url'] = instance.imageUrl;
  }
  return val;
}
