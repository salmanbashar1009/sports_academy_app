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
  imageUrl: json['imageUrl'] as String?,
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String?,
  dateOfBirth: json['dateOfBirth'] as String?,
  gender: json['gender'] as String?,
  phone: json['phone'] == null
      ? null
      : Phone.fromJson(json['phone'] as Map<String, dynamic>),
  location: json['location'] == null
      ? null
      : Location.fromJson(json['location'] as Map<String, dynamic>),
  otp: json['otp'] as String?,
  otpExpiresIn: json['otpExpiresIn'] as String?,
  role: json['role'] as String,
  team: json['team'] == null
      ? null
      : Team.fromJson(json['team'] as Map<String, dynamic>),
  parentInvitationToken: json['parentInvitationToken'] as String?,
  isPremium: json['isPremium'] as bool?,
  premiumExpiresAt: json['premiumExpiresAt'] as String?,
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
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
  'team': instance.team,
  'parentInvitationToken': instance.parentInvitationToken,
  'isPremium': instance.isPremium,
  'premiumExpiresAt': instance.premiumExpiresAt,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

Team _$TeamFromJson(Map<String, dynamic> json) => Team(
  id: json['_id'] as String,
  creatorId: json['creatorId'] as String,
  teamName: json['teamName'] as String,
  sport: json['sport'] as String,
  invitationToken: json['invitationToken'] as String,
  members: (json['members'] as List<dynamic>?)
      ?.map((e) => Members.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
  version: (json['__v'] as num?)?.toInt(),
);

Map<String, dynamic> _$TeamToJson(Team instance) => <String, dynamic>{
  '_id': instance.id,
  'creatorId': instance.creatorId,
  'teamName': instance.teamName,
  'sport': instance.sport,
  'invitationToken': instance.invitationToken,
  'members': instance.members,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
  '__v': instance.version,
};

Members _$MembersFromJson(Map<String, dynamic> json) => Members(
  userId: json['userId'] as String,
  status: json['status'] as String,
  joinedAt: json['joinedAt'] as String?,
  position: json['position'] as String?,
);

Map<String, dynamic> _$MembersToJson(Members instance) => <String, dynamic>{
  'userId': instance.userId,
  'status': instance.status,
  'joinedAt': instance.joinedAt,
  'position': instance.position,
};

Phone _$PhoneFromJson(Map<String, dynamic> json) => Phone(
  flag: json['flag'] as String?,
  code: json['code'] as String?,
  number: json['number'] as String?,
);

Map<String, dynamic> _$PhoneToJson(Phone instance) => <String, dynamic>{
  'flag': instance.flag,
  'code': instance.code,
  'number': instance.number,
};

Location _$LocationFromJson(Map<String, dynamic> json) => Location(
  lat: (json['lat'] as num?)?.toInt(),
  lng: (json['lng'] as num?)?.toInt(),
);

Map<String, dynamic> _$LocationToJson(Location instance) => <String, dynamic>{
  'lat': instance.lat,
  'lng': instance.lng,
};
