import 'dart:convert';

class Restaurant {
  final int? id;
  final String? name, description, address, city, phone, email, website, image, certificationImage;
  final String? state;
  final bool? halalCertified;
  final Map<String, dynamic>? openingHours;

  Restaurant({
    this.id,
    this.name,
    this.description,
    this.address,
    this.city,
    this.phone,
    this.email,
    this.website,
    this.image,
    this.certificationImage,
    this.halalCertified,
    this.state,
    this.openingHours,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      phone: json['phone'],
      email: json['email'],
      website: json['website'],
      image: json['image'],
      certificationImage: json['certification_image'],
      halalCertified: json['halal_certified'] == 1,
      //openingHours: Map<String, dynamic>.from(jsonDecode(json['opening_hours'] ?? '{}')),
    );
  }
}
