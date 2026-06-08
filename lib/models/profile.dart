class Profile {
  final String id;
  final String role;
  final String fullName;
  final String? city;
  final String? phone;

  Profile({
    required this.id,
    required this.role,
    required this.fullName,
    this.city,
    this.phone,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'],
      role: json['role'],
      fullName: json['full_name'],
      city: json['city'],
      phone: json['phone'],
    );
  }
}

class Actor {
  final String id;
  final String fullName;
  final int? age;
  final int? heightCm;
  final int? weightKg;
  final String? eyeColor;
  final String? hairColor;
  final String? gender;
  final List<String> languages;
  final List<String> skills;
  final String? bio;
  final String? photoUrl;
  final bool isAvailable;

  Actor({
    required this.id,
    required this.fullName,
    this.age,
    this.heightCm,
    this.weightKg,
    this.eyeColor,
    this.hairColor,
    this.gender,
    this.languages = const [],
    this.skills = const [],
    this.bio,
    this.photoUrl,
    this.isAvailable = true,
  });

  factory Actor.fromJson(Map<String, dynamic> json) {
    return Actor(
      id: json['id'],
      fullName: json['profiles']?['full_name'] ?? '',
      age: json['age'],
      heightCm: json['height_cm'],
      weightKg: json['weight_kg'],
      eyeColor: json['eye_color'],
      hairColor: json['hair_color'],
      gender: json['gender'],
      languages: List<String>.from(json['languages'] ?? []),
      skills: List<String>.from(json['skills'] ?? []),
      bio: json['bio'],
      photoUrl: json['photo_url'],
      isAvailable: json['is_available'] ?? true,
    );
  }
}