// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    LoginResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: LoginData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LoginResponseToJson(LoginResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

LoginData _$LoginDataFromJson(Map<String, dynamic> json) => LoginData(
  accessToken: json['accessToken'] as String,
  refreshToken: json['refreshToken'] as String,
  user: User.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$LoginDataToJson(LoginData instance) => <String, dynamic>{
  'accessToken': instance.accessToken,
  'refreshToken': instance.refreshToken,
  'user': instance.user,
};

User _$UserFromJson(Map<String, dynamic> json) => User(
  id: json['_id'] as String,
  email: json['email'] as String,
  signInMethod: json['signInMethod'] as String,
  imageUrl: json['imageUrl'] as String,
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  dateOfBirth: json['dateOfBirth'] as String?,
  gender: json['gender'] as String?,
  phone: json['phone'] as String,
  location: Location.fromJson(json['location'] as Map<String, dynamic>),
  otp: json['otp'] as String?,
  otpExpiresIn: json['otpExpiresIn'] as String?,
  role: json['role'] as String,
  coachPermissions: json['coachPermissions'] as String?,
  coachInvitationToken: json['coachInvitationToken'] as String?,
  strengthCoachPermissions: json['strengthCoachPermissions'] as String?,
  strengthCoachInvitationToken: json['strengthCoachInvitationToken'] as String?,
  statsPermissions: json['statsPermissions'] as String?,
  statsInvitationToken: json['statsInvitationToken'] as String?,
  selectorPermissions: json['selectorPermissions'] as String?,
  selectorInvitationToken: json['selectorInvitationToken'] as String?,
  kitManPermissions: json['kitManPermissions'] as String?,
  kitManInvitationToken: json['kitManInvitationToken'] as String?,
  teamId: json['teamId'] as String?,
  childOf: json['childOf'] as List<dynamic>,
  playerInvitationToken: json['playerInvitationToken'] as String?,
  position: json['position'] as String,
  matchAttendance: json['matchAttendance'] as String?,
  trainingAttendance: json['trainingAttendance'] as String?,
  gymAttendance: json['gymAttendance'] as String?,
  recoveryAttendance: json['recoveryAttendance'] as String?,
  personalSessions: json['personalSessions'] as String?,
  fitnessTestResults: json['fitnessTestResults'] as List<dynamic>,
  injuries: json['injuries'] as List<dynamic>,
  parentInvitationToken: json['parentInvitationToken'] as String?,
  parentOf: json['parentOf'] as List<dynamic>,
  myCreatedTeams: (json['myCreatedTeams'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  sport: json['sport'] as String,
  teamName: json['teamName'] as String,
  stripeCustomerId: json['stripeCustomerId'] as String?,
  isPremium: json['isPremium'] as bool?,
  premiumExpiresAt: json['premiumExpiresAt'] as String?,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  '_id': instance.id,
  'email': instance.email,
  'signInMethod': instance.signInMethod,
  'imageUrl': instance.imageUrl,
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'dateOfBirth': instance.dateOfBirth,
  'gender': instance.gender,
  'phone': instance.phone,
  'location': instance.location,
  'otp': instance.otp,
  'otpExpiresIn': instance.otpExpiresIn,
  'role': instance.role,
  'coachPermissions': instance.coachPermissions,
  'coachInvitationToken': instance.coachInvitationToken,
  'strengthCoachPermissions': instance.strengthCoachPermissions,
  'strengthCoachInvitationToken': instance.strengthCoachInvitationToken,
  'statsPermissions': instance.statsPermissions,
  'statsInvitationToken': instance.statsInvitationToken,
  'selectorPermissions': instance.selectorPermissions,
  'selectorInvitationToken': instance.selectorInvitationToken,
  'kitManPermissions': instance.kitManPermissions,
  'kitManInvitationToken': instance.kitManInvitationToken,
  'teamId': instance.teamId,
  'childOf': instance.childOf,
  'playerInvitationToken': instance.playerInvitationToken,
  'position': instance.position,
  'matchAttendance': instance.matchAttendance,
  'trainingAttendance': instance.trainingAttendance,
  'gymAttendance': instance.gymAttendance,
  'recoveryAttendance': instance.recoveryAttendance,
  'personalSessions': instance.personalSessions,
  'fitnessTestResults': instance.fitnessTestResults,
  'injuries': instance.injuries,
  'parentInvitationToken': instance.parentInvitationToken,
  'parentOf': instance.parentOf,
  'myCreatedTeams': instance.myCreatedTeams,
  'sport': instance.sport,
  'teamName': instance.teamName,
  'stripeCustomerId': instance.stripeCustomerId,
  'isPremium': instance.isPremium,
  'premiumExpiresAt': instance.premiumExpiresAt,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

Location _$LocationFromJson(Map<String, dynamic> json) => Location(
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
);

Map<String, dynamic> _$LocationToJson(Location instance) => <String, dynamic>{
  'lat': instance.lat,
  'lng': instance.lng,
};
