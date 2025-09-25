class Vendor {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String logoUrl; // Brand logo
  final String location;
  final bool isOpen;
  final double rating;
  final int reviewCount;
  final List<FoodCategory> categories;
  final String phone;
  final String email;
  final List<String> operatingHours;
  final double deliveryFee;
  final int estimatedPrepTime; // in minutes
  final String ownerName;
  final String ownerEmail;
  final bool isVerified;
  final List<VendorOffer> offers;
  final VendorBranding branding;

  Vendor({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.location,
    required this.isOpen,
    required this.rating,
    required this.reviewCount,
    required this.categories,
    required this.phone,
    required this.email,
    required this.operatingHours,
    this.deliveryFee = 0.0,
    this.estimatedPrepTime = 30,
    this.logoUrl = '',
    this.ownerName = '',
    this.ownerEmail = '',
    this.isVerified = false,
    this.offers = const [],
    this.branding = const VendorBranding(
      primaryColor: '#1E3A8A',
      secondaryColor: '#3B82F6',
      accentColor: '#60A5FA',
    ),
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      location: json['location'],
      isOpen: json['isOpen'],
      rating: json['rating']?.toDouble() ?? 0.0,
      reviewCount: json['reviewCount'] ?? 0,
      categories: (json['categories'] as List?)
          ?.map((e) => FoodCategory.values.firstWhere(
                (cat) => cat.toString() == 'FoodCategory.$e',
              ))
          .toList() ?? [],
      phone: json['phone'],
      email: json['email'],
      operatingHours: List<String>.from(json['operatingHours'] ?? []),
      deliveryFee: json['deliveryFee']?.toDouble() ?? 0.0,
      estimatedPrepTime: json['estimatedPrepTime'] ?? 30,
      logoUrl: json['logoUrl'] ?? '',
      ownerName: json['ownerName'] ?? '',
      ownerEmail: json['ownerEmail'] ?? '',
      isVerified: json['isVerified'] ?? false,
      offers: (json['offers'] as List?)
          ?.map((e) => VendorOffer.fromJson(e))
          .toList() ?? [],
      branding: json['branding'] != null 
          ? VendorBranding.fromJson(json['branding'])
          : const VendorBranding(
              primaryColor: '#1E3A8A',
              secondaryColor: '#3B82F6',
              accentColor: '#60A5FA',
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'logoUrl': logoUrl,
      'location': location,
      'isOpen': isOpen,
      'rating': rating,
      'reviewCount': reviewCount,
      'categories': categories.map((e) => e.toString().split('.').last).toList(),
      'phone': phone,
      'email': email,
      'operatingHours': operatingHours,
      'deliveryFee': deliveryFee,
      'estimatedPrepTime': estimatedPrepTime,
      'ownerName': ownerName,
      'ownerEmail': ownerEmail,
      'isVerified': isVerified,
      'offers': offers.map((e) => e.toJson()).toList(),
      'branding': branding.toJson(),
    };
  }
}

enum FoodCategory {
  fastFood,
  healthy,
  vegetarian,
  nonVegetarian,
  beverages,
  desserts,
  snacks,
  breakfast,
  lunch,
  dinner,
}

class VendorOffer {
  final String id;
  final String title;
  final String description;
  final OfferType type;
  final double value; // Discount amount or percentage
  final DateTime startDate;
  final DateTime endDate;
  final List<String> applicableItems;
  final bool isActive;
  final String termsAndConditions;

  VendorOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    required this.startDate,
    required this.endDate,
    this.applicableItems = const [],
    this.isActive = true,
    this.termsAndConditions = '',
  });

  factory VendorOffer.fromJson(Map<String, dynamic> json) {
    return VendorOffer(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: OfferType.values.firstWhere(
        (e) => e.toString() == 'OfferType.${json['type']}',
      ),
      value: json['value']?.toDouble() ?? 0.0,
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      applicableItems: List<String>.from(json['applicableItems'] ?? []),
      isActive: json['isActive'] ?? true,
      termsAndConditions: json['termsAndConditions'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.toString().split('.').last,
      'value': value,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'applicableItems': applicableItems,
      'isActive': isActive,
      'termsAndConditions': termsAndConditions,
    };
  }
}

enum OfferType {
  flatDiscount, // Fixed amount discount
  percentageDiscount, // Percentage discount
  buyOneGetOne, // BOGO offers
  comboOffer, // Combo deals
  happyHour, // Time-based discounts
  walletDiscount, // Extra discount for wallet payments
}

class VendorBranding {
  final String primaryColor;
  final String secondaryColor;
  final String accentColor;
  final String fontFamily;
  final String tagline;
  final List<String> brandImages;

  const VendorBranding({
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    this.fontFamily = 'Poppins',
    this.tagline = '',
    this.brandImages = const [],
  });

  factory VendorBranding.fromJson(Map<String, dynamic> json) {
    return VendorBranding(
      primaryColor: json['primaryColor'] ?? '#1E3A8A',
      secondaryColor: json['secondaryColor'] ?? '#3B82F6',
      accentColor: json['accentColor'] ?? '#60A5FA',
      fontFamily: json['fontFamily'] ?? 'Poppins',
      tagline: json['tagline'] ?? '',
      brandImages: List<String>.from(json['brandImages'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'accentColor': accentColor,
      'fontFamily': fontFamily,
      'tagline': tagline,
      'brandImages': brandImages,
    };
  }
}
