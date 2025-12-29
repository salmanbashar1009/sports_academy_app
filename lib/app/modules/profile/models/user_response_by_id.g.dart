// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_response_by_id.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserResponseByID _$UserResponseByIDFromJson(Map<String, dynamic> json) =>
    UserResponseByID(
      isPremium: json['isPremium'] as bool,
      coachPermissions: json['coachPermissions'] as String?,
      strengthCoachPermissions: json['strengthCoachPermissions'] as String?,
      statsPermissions: json['statsPermissions'] as String?,
      selectorPermissions: json['selectorPermissions'] as String?,
      kitManPermissions: json['kitManPermissions'] as String?,
      id: json['_id'] as String,
      email: json['email'] as String,
      password: json['password'] as String?,
      signInMethod: json['signInMethod'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      role: json['role'] as String,
      childOf: json['childOf'] as List<dynamic>,
      parentOf: json['parentOf'] as List<dynamic>,
      myCreatedTeams: (json['myCreatedTeams'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      sport: json['sport'] as String,
      teamName: json['teamName'] as String?,
      fitnessTestResults: json['fitnessTestResults'] as List<dynamic>,
      injuries: json['injuries'] as List<dynamic>,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      v: (json['__v'] as num?)?.toInt(),
      imageUrl: json['imageUrl'] as String?,
      phone: json['phone'] as String?,
      position: json['position'] as String?,
      location: json['location'] == null
          ? null
          : Location.fromJson(json['location'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$UserResponseByIDToJson(UserResponseByID instance) =>
    <String, dynamic>{
      'isPremium': instance.isPremium,
      'coachPermissions': instance.coachPermissions,
      'strengthCoachPermissions': instance.strengthCoachPermissions,
      'statsPermissions': instance.statsPermissions,
      'selectorPermissions': instance.selectorPermissions,
      'kitManPermissions': instance.kitManPermissions,
      '_id': instance.id,
      'email': instance.email,
      'password': instance.password,
      'signInMethod': instance.signInMethod,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'role': instance.role,
      'childOf': instance.childOf,
      'parentOf': instance.parentOf,
      'myCreatedTeams': instance.myCreatedTeams,
      'sport': instance.sport,
      'teamName': instance.teamName,
      'fitnessTestResults': instance.fitnessTestResults,
      'injuries': instance.injuries,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      '__v': instance.v,
      'imageUrl': instance.imageUrl,
      'phone': instance.phone,
      'position': instance.position,
      'location': instance.location,
    };

Location _$LocationFromJson(Map<String, dynamic> json) => Location(
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
);

Map<String, dynamic> _$LocationToJson(Location instance) => <String, dynamic>{
  'lat': instance.lat,
  'lng': instance.lng,
};
