import 'package:json_annotation/json_annotation.dart';

part 'edit_profile_request.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class EditProfileRequest {
  final String? firstName;
  final String? lastName;
  final String? phone;
  @JsonKey(fromJson: _parseLocation, toJson: _locationToJson)
  final Location? location;
  final String? position;
  final int? age;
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

  static Location? _parseLocation(dynamic value) {
    if (value is Map<String, dynamic>) {
      return Location.fromJson(value);
    }
    return null;
  }

  static Map<String, dynamic>? _locationToJson(Location? location) =>
      location?.toJson();
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Location {
  final double lat;
  final double lng;

  Location({required this.lat, required this.lng});

  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);

  Map<String, dynamic> toJson() => _$LocationToJson(this);
}