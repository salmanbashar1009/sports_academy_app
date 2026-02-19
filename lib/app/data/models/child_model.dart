class ChildModel {
  final bool? success;
  final String? message;
  final List<ChildData>? data;

  ChildModel({this.success, this.message, this.data});

  factory ChildModel.fromJson(Map<String, dynamic> json) => ChildModel(
    success: json["success"],
    message: json["message"],
    data: json["data"] == null
        ? []
        : List<ChildData>.from(json["data"]!.map((x) => ChildData.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class ChildData {
  final String? childId;
  final String? name;
  final int? age;
  final String? status;
  final String? teamName;
  final String? position;
  final String? notes;
  final DateTime? joinedAt;

  ChildData({
    this.childId,
    this.name,
    this.age,
    this.status,
    this.teamName,
    this.position,
    this.notes,
    this.joinedAt,
  });

  factory ChildData.fromJson(Map<String, dynamic> json) => ChildData(
    childId: json["childId"],
    name: json["name"],
    age: json["age"],
    status: json["status"],
    teamName: json["teamName"],
    position: json["position"],
    notes: json["notes"],
    joinedAt: json["joinedAt"] == null
        ? null
        : DateTime.parse(json["joinedAt"]),
  );

  Map<String, dynamic> toJson() => {
    "childId": childId,
    "name": name,
    "age": age,
    "status": status,
    "teamName": teamName,
    "position": position,
    "notes": notes,
    "joinedAt": joinedAt?.toIso8601String(),
  };
}
