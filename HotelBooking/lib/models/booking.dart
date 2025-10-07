class Booking {
  final String id;
  final String guestName;
  final String email;
  final String phone;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final String roomType;
  final int numberOfGuests;
  final int numberOfRooms;
  final String bedPreference;
  final bool breakfastIncluded;
  final bool airportShuttle;
  final String specialRequests;
  final bool agreedToTerms;
  final bool wantsNotifications;
  final DateTime createdAt;
  final double totalPrice;

  Booking({
    required this.id,
    required this.guestName,
    required this.email,
    required this.phone,
    required this.checkInDate,
    required this.checkOutDate,
    required this.roomType,
    required this.numberOfGuests,
    required this.numberOfRooms,
    required this.bedPreference,
    required this.breakfastIncluded,
    required this.airportShuttle,
    required this.specialRequests,
    required this.agreedToTerms,
    required this.wantsNotifications,
    required this.createdAt,
    required this.totalPrice,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'guestName': guestName,
      'email': email,
      'phone': phone,
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
      'roomType': roomType,
      'numberOfGuests': numberOfGuests,
      'numberOfRooms': numberOfRooms,
      'bedPreference': bedPreference,
      'breakfastIncluded': breakfastIncluded,
      'airportShuttle': airportShuttle,
      'specialRequests': specialRequests,
      'agreedToTerms': agreedToTerms,
      'wantsNotifications': wantsNotifications,
      'createdAt': createdAt.toIso8601String(),
      'totalPrice': totalPrice,
    };
  }
}
