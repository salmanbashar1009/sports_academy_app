// /// Request model for editing user profile
// class EditProfileRequest {
//   final String? firstName;
//   final String? lastName;
//   final String? phone;
//   final String? location; // Now a simple String to match backend ("city, country" format)
//   final String? position;
//   final int? age; // Kept optional for future use (not present in current API response)
//   final String? imageUrl;
//
//   EditProfileRequest({
//     this.firstName,
//     this.lastName,
//     this.phone,
//     this.location,
//     this.position,
//     this.age,
//     this.imageUrl,
//   });
//
//   factory EditProfileRequest.fromJson(Map<String, dynamic> json) {
//     return EditProfileRequest(
//       firstName: json['first_name'],
//       lastName: json['last_name'],
//       phone: json['phone'],
//       location: json['location'],
//       position: json['position'],
//       age: json['age'],
//       imageUrl: json['image_url'],
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     if (firstName != null) data['first_name'] = firstName;
//     if (lastName != null) data['last_name'] = lastName;
//     if (phone != null) data['phone'] = phone;
//     if (location != null) data['location'] = location;
//     if (position != null) data['position'] = position;
//     if (age != null) data['age'] = age;
//     if (imageUrl != null) data['image_url'] = imageUrl;
//     return data;
//   }
// }
