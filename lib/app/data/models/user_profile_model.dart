class UserProfile {
  String? id;
  String? email;
  String? signInMethod;
  String? imageUrl;
  String? firstName;
  String? lastName;
  String? dateOfBirth;
  String? gender;
  Phone? phone;
  String? location;
  String? otp;
  String? otpExpiresIn;
  String? role;
  String? coachPermissions;
  String? coachInvitationToken;
  String? strengthCoachPermissions;
  String? strengthCoachInvitationToken;
  String? statsPermissions;
  String? statsInvitationToken;
  String? selectorPermissions;
  String? selectorInvitationToken;
  String? kitManPermissions;
  String? kitManInvitationToken;
  String? teamId;
  List<dynamic>? childOf;
  String? playerInvitationToken;
  String? position;
  dynamic matchAttendance;
  dynamic trainingAttendance;
  dynamic gymAttendance;
  dynamic recoveryAttendance;
  dynamic personalSessions;
  List<dynamic>? fitnessTestResults;
  List<dynamic>? injuries;
  String? parentInvitationToken;
  List<dynamic>? parentOf;
  List<dynamic>? myCreatedTeams;
  String? sport;
  String? teamName;
  String? stripeCustomerId;
  bool? isPremium;
  String? premiumExpiresAt;
  String? createdAt;
  String? updatedAt;

  UserProfile({
    this.id,
    this.email,
    this.signInMethod,
    this.imageUrl,
    this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.gender,
    this.phone,
    this.location,
    this.otp,
    this.otpExpiresIn,
    this.role,
    this.coachPermissions,
    this.coachInvitationToken,
    this.strengthCoachPermissions,
    this.strengthCoachInvitationToken,
    this.statsPermissions,
    this.statsInvitationToken,
    this.selectorPermissions,
    this.selectorInvitationToken,
    this.kitManPermissions,
    this.kitManInvitationToken,
    this.teamId,
    this.childOf,
    this.playerInvitationToken,
    this.position,
    this.matchAttendance,
    this.trainingAttendance,
    this.gymAttendance,
    this.recoveryAttendance,
    this.personalSessions,
    this.fitnessTestResults,
    this.injuries,
    this.parentInvitationToken,
    this.parentOf,
    this.myCreatedTeams,
    this.sport,
    this.teamName,
    this.stripeCustomerId,
    this.isPremium,
    this.premiumExpiresAt,
    this.createdAt,
    this.updatedAt,
  });

  UserProfile.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    email = json['email'];
    signInMethod = json['signInMethod'];
    imageUrl = json['imageUrl'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    dateOfBirth = json['dateOfBirth'];
    gender = json['gender'];
    phone = json['phone'] != null ? Phone.fromJson(json['phone']) : null;
    location = json['location'];
    otp = json['otp'];
    otpExpiresIn = json['otpExpiresIn'];
    role = json['role'];
    coachPermissions = json['coachPermissions'];
    coachInvitationToken = json['coachInvitationToken'];
    strengthCoachPermissions = json['strengthCoachPermissions'];
    strengthCoachInvitationToken = json['strengthCoachInvitationToken'];
    statsPermissions = json['statsPermissions'];
    statsInvitationToken = json['statsInvitationToken'];
    selectorPermissions = json['selectorPermissions'];
    selectorInvitationToken = json['selectorInvitationToken'];
    kitManPermissions = json['kitManPermissions'];
    kitManInvitationToken = json['kitManInvitationToken'];
    teamId = json['teamId'];
    childOf = json['childOf'];
    playerInvitationToken = json['playerInvitationToken'];
    position = json['position'];
    matchAttendance = json['matchAttendance'];
    trainingAttendance = json['trainingAttendance'];
    gymAttendance = json['gymAttendance'];
    recoveryAttendance = json['recoveryAttendance'];
    personalSessions = json['personalSessions'];
    if (json['fitnessTestResults'] != null) {
      fitnessTestResults = List<dynamic>.from(json['fitnessTestResults']);
    }
    if (json['injuries'] != null) {
      injuries = List<dynamic>.from(json['injuries']);
    }
    parentInvitationToken = json['parentInvitationToken'];
    parentOf = json['parentOf'];
    myCreatedTeams = json['myCreatedTeams'];
    sport = json['sport'];
    teamName = json['teamName'];
    stripeCustomerId = json['stripeCustomerId'];
    isPremium = json['isPremium'];
    premiumExpiresAt = json['premiumExpiresAt'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['email'] = email;
    data['signInMethod'] = signInMethod;
    data['imageUrl'] = imageUrl;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['dateOfBirth'] = dateOfBirth;
    data['gender'] = gender;
    if (phone != null) {
      data['phone'] = phone!.toJson();
    }
    data['location'] = location;
    data['otp'] = otp;
    data['otpExpiresIn'] = otpExpiresIn;
    data['role'] = role;
    data['coachPermissions'] = coachPermissions;
    data['coachInvitationToken'] = coachInvitationToken;
    data['strengthCoachPermissions'] = strengthCoachPermissions;
    data['strengthCoachInvitationToken'] = strengthCoachInvitationToken;
    data['statsPermissions'] = statsPermissions;
    data['statsInvitationToken'] = statsInvitationToken;
    data['selectorPermissions'] = selectorPermissions;
    data['selectorInvitationToken'] = selectorInvitationToken;
    data['kitManPermissions'] = kitManPermissions;
    data['kitManInvitationToken'] = kitManInvitationToken;
    data['teamId'] = teamId;
    data['childOf'] = childOf;
    data['playerInvitationToken'] = playerInvitationToken;
    data['position'] = position;
    data['matchAttendance'] = matchAttendance;
    data['trainingAttendance'] = trainingAttendance;
    data['gymAttendance'] = gymAttendance;
    data['recoveryAttendance'] = recoveryAttendance;
    data['personalSessions'] = personalSessions;
    data['fitnessTestResults'] = fitnessTestResults;
    data['injuries'] = injuries;
    data['parentInvitationToken'] = parentInvitationToken;
    data['parentOf'] = parentOf;
    data['myCreatedTeams'] = myCreatedTeams;
    data['sport'] = sport;
    data['teamName'] = teamName;
    data['stripeCustomerId'] = stripeCustomerId;
    data['isPremium'] = isPremium;
    data['premiumExpiresAt'] = premiumExpiresAt;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

class Phone {
  String? flag;
  String? code;
  String? number;

  Phone({this.flag, this.code, this.number});

  Phone.fromJson(Map<String, dynamic> json) {
    flag = json['flag'];
    code = json['code'];
    number = json['number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['flag'] = flag;
    data['code'] = code;
    data['number'] = number;
    return data;
  }
}
