import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/booking.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specialRequestsController = TextEditingController();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  String _roomType = 'Standard Room';
  int _numberOfGuests = 1;
  int _numberOfRooms = 1;
  String _bedPreference = 'King Bed';
  bool _breakfastIncluded = false;
  bool _airportShuttle = false;
  bool _agreedToTerms = false;
  bool _wantsNotifications = true;
  
  // Requirement 10: Local list to store bookings
  final List<Booking> _bookings = [];

  final Map<String, double> _roomPrices = {
    'Standard Room': 100.0,
    'Deluxe Room': 150.0,
    'Suite': 250.0,
    'Presidential Suite': 500.0,
  };
  
  final double _breakfastPrice = 15.0;
  final double _shuttlePrice = 25.0;

  static const Color primaryColor = Color(0xFFD97706); // Amber-600
  static const Color accentColor = Color(0xFF6366F1); // Blue
  static const Color backgroundColor = Color(0xFFFEFCE8); // Light Off-White
  static const Color darkGray = Color(0xFF374151);
  static const Color lightBackground = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _specialRequestsController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Requirement 8: Date picker for check-in
  Future<void> _selectCheckInDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _checkInDate = picked;
        // Reset check-out if it's before check-in
        if (_checkOutDate != null && _checkOutDate!.isBefore(picked)) {
          _checkOutDate = null;
        }
      });
    }
  }

  // Requirement 8: Date picker for check-out
  Future<void> _selectCheckOutDate() async {
    final DateTime firstDate = _checkInDate ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: firstDate.add(const Duration(days: 1)),
      firstDate: firstDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _checkOutDate = picked;
      });
    }
  }

  double _calculateTotalPrice() {
    if (_checkInDate == null || _checkOutDate == null) {
      return 0.0;
    }
    
    final nights = _checkOutDate!.difference(_checkInDate!).inDays;
    final roomPrice = _roomPrices[_roomType] ?? 0.0;
    double total = roomPrice * nights * _numberOfRooms;
    
    if (_breakfastIncluded) {
      total += _breakfastPrice * nights * _numberOfGuests;
    }
    
    if (_airportShuttle) {
      total += _shuttlePrice * 2; // Round trip
    }
    
    return total;
  }

  void _submitBooking() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_checkInDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select check-in date'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    if (_checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select check-out date'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please agree to terms and conditions'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    // Requirement 10: Save to local list
    final booking = Booking(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      guestName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      checkInDate: _checkInDate!,
      checkOutDate: _checkOutDate!,
      roomType: _roomType,
      numberOfGuests: _numberOfGuests,
      numberOfRooms: _numberOfRooms,
      bedPreference: _bedPreference,
      breakfastIncluded: _breakfastIncluded,
      airportShuttle: _airportShuttle,
      specialRequests: _specialRequestsController.text,
      agreedToTerms: _agreedToTerms,
      wantsNotifications: _wantsNotifications,
      createdAt: DateTime.now(),
      totalPrice: _calculateTotalPrice(),
    );

    setState(() {
      _bookings.add(booking);
      // Clear form
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _specialRequestsController.clear();
      _checkInDate = null;
      _checkOutDate = null;
      _roomType = 'Standard Room';
      _numberOfGuests = 1;
      _numberOfRooms = 1;
      _bedPreference = 'King Bed';
      _breakfastIncluded = false;
      _airportShuttle = false;
      _agreedToTerms = false;
      _wantsNotifications = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Booking submitted successfully!'),
        backgroundColor: primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _deleteBooking(String id) {
    setState(() {
      _bookings.removeWhere((booking) => booking.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Booking deleted'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPrice = _calculateTotalPrice();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Book a Room',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: lightBackground,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: primaryColor,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Guest Information',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: darkGray,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person, color: primaryColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: backgroundColor.withOpacity(0.3),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email, color: primaryColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: backgroundColor.withOpacity(0.3),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!value.contains('@')) {
                                return 'Email must contain @';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: 'Phone Number',
                              prefixIcon: Icon(Icons.phone, color: primaryColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: backgroundColor.withOpacity(0.3),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your phone number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 28),
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: accentColor,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Booking Details',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: darkGray,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          DropdownButtonFormField<String>(
                            value: _roomType,
                            decoration: InputDecoration(
                              labelText: 'Room Type',
                              prefixIcon: Icon(Icons.hotel, color: accentColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: accentColor, width: 2),
                              ),
                              filled: true,
                              fillColor: backgroundColor.withOpacity(0.3),
                            ),
                            isExpanded: true,
                            items: [
                              DropdownMenuItem(
                                value: 'Standard Room',
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        'Standard Room',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '₱${_roomPrices['Standard Room']!.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Deluxe Room',
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        'Deluxe Room',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '₱${_roomPrices['Deluxe Room']!.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Suite',
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        'Suite',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '₱${_roomPrices['Suite']!.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Presidential Suite',
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        'Presidential Suite',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '₱${_roomPrices['Presidential Suite']!.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _roomType = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Bed Preference',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: darkGray,
                            ),
                          ),
                          const SizedBox(height: 8),
                          RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('King Bed'),
                            value: 'King Bed',
                            groupValue: _bedPreference,
                            activeColor: accentColor,
                            onChanged: (value) {
                              setState(() {
                                _bedPreference = value!;
                              });
                            },
                          ),
                          RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Queen Bed'),
                            value: 'Queen Bed',
                            groupValue: _bedPreference,
                            activeColor: accentColor,
                            onChanged: (value) {
                              setState(() {
                                _bedPreference = value!;
                              });
                            },
                          ),
                          RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Twin Beds'),
                            value: 'Twin Beds',
                            groupValue: _bedPreference,
                            activeColor: accentColor,
                            onChanged: (value) {
                              setState(() {
                                _bedPreference = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            value: _numberOfGuests,
                            decoration: InputDecoration(
                              labelText: 'Number of Guests',
                              prefixIcon: Icon(Icons.people, color: accentColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: accentColor, width: 2),
                              ),
                              filled: true,
                              fillColor: backgroundColor.withOpacity(0.3),
                            ),
                            items: List.generate(8, (index) => index + 1)
                                .map((count) => DropdownMenuItem(
                                      value: count,
                                      child: Text('$count ${count == 1 ? 'guest' : 'guests'}'),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _numberOfGuests = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            value: _numberOfRooms,
                            decoration: InputDecoration(
                              labelText: 'Number of Rooms',
                              prefixIcon: Icon(Icons.meeting_room, color: accentColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: accentColor, width: 2),
                              ),
                              filled: true,
                              fillColor: backgroundColor.withOpacity(0.3),
                            ),
                            items: List.generate(5, (index) => index + 1)
                                .map((count) => DropdownMenuItem(
                                      value: count,
                                      child: Text('$count ${count == 1 ? 'room' : 'rooms'}'),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _numberOfRooms = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 20),
                          InkWell(
                            onTap: _selectCheckInDate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                                color: backgroundColor.withOpacity(0.3),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today, color: primaryColor),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _checkInDate == null
                                          ? 'Check-in Date'
                                          : 'Check-in: ${DateFormat('MMM dd, yyyy').format(_checkInDate!)}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: _checkInDate == null ? Colors.grey.shade600 : darkGray,
                                        fontWeight: _checkInDate == null ? FontWeight.normal : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            onTap: _checkInDate == null ? null : _selectCheckOutDate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                                color: _checkInDate == null 
                                    ? Colors.grey.shade100 
                                    : backgroundColor.withOpacity(0.3),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    color: _checkInDate == null ? Colors.grey.shade400 : primaryColor,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _checkOutDate == null
                                          ? 'Check-out Date'
                                          : 'Check-out: ${DateFormat('MMM dd, yyyy').format(_checkOutDate!)}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: _checkOutDate == null ? Colors.grey.shade600 : darkGray,
                                        fontWeight: _checkOutDate == null ? FontWeight.normal : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _specialRequestsController,
                            decoration: InputDecoration(
                              labelText: 'Special Requests (Optional)',
                              prefixIcon: Icon(Icons.note, color: primaryColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: backgroundColor.withOpacity(0.3),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Additional Services',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: darkGray,
                            ),
                          ),
                          const SizedBox(height: 8),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Include Breakfast'),
                            subtitle: Text('Add breakfast to your stay (+₱${_breakfastPrice.toStringAsFixed(0)}/person/night)'),
                            value: _breakfastIncluded,
                            activeColor: accentColor,
                            onChanged: (value) {
                              setState(() {
                                _breakfastIncluded = value ?? false;
                              });
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Airport Shuttle Service'),
                            subtitle: Text('Free pickup and drop-off (+₱${_shuttlePrice.toStringAsFixed(0)} round trip)'),
                            value: _airportShuttle,
                            activeColor: accentColor,
                            onChanged: (value) {
                              setState(() {
                                _airportShuttle = value ?? false;
                              });
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Receive Notifications'),
                            subtitle: const Text('Get updates about your booking'),
                            value: _wantsNotifications,
                            activeColor: accentColor,
                            onChanged: (value) {
                              setState(() {
                                _wantsNotifications = value;
                              });
                            },
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('I agree to terms and conditions'),
                            value: _agreedToTerms,
                            activeColor: accentColor,
                            onChanged: (value) {
                              setState(() {
                                _agreedToTerms = value ?? false;
                              });
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          const SizedBox(height: 20),
                          if (_checkInDate != null && _checkOutDate != null) ...[
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    backgroundColor,
                                    backgroundColor.withOpacity(0.5),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: primaryColor.withOpacity(0.3), width: 2),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.receipt_long, color: primaryColor, size: 24),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Price Summary',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: darkGray,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${_checkOutDate!.difference(_checkInDate!).inDays} nights × ${_numberOfRooms} room(s)',
                                        style: const TextStyle(fontSize: 15),
                                      ),
                                      Text(
                                        '₱${(_roomPrices[_roomType]! * _checkOutDate!.difference(_checkInDate!).inDays * _numberOfRooms).toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_breakfastIncluded) ...[
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Breakfast × ${_numberOfGuests} guest(s)',
                                          style: const TextStyle(fontSize: 15),
                                        ),
                                        Text(
                                          '₱${(_breakfastPrice * _checkOutDate!.difference(_checkInDate!).inDays * _numberOfGuests).toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (_airportShuttle) ...[
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Airport Shuttle',
                                          style: TextStyle(fontSize: 15),
                                        ),
                                        Text(
                                          '₱${(_shuttlePrice * 2).toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  Divider(color: primaryColor.withOpacity(0.3), thickness: 1.5),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Total',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: darkGray,
                                        ),
                                      ),
                                      Text(
                                        '₱${currentPrice.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _submitBooking,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shadowColor: primaryColor.withOpacity(0.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle_outline, size: 24),
                                  SizedBox(width: 8),
                                  Text(
                                    'Confirm Booking',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (_bookings.isNotEmpty) ...[
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 28,
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Your Bookings',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: darkGray,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ..._bookings.map((booking) {
                  final nights = booking.checkOutDate.difference(booking.checkInDate).inDays;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: [
                              Colors.white,
                              backgroundColor.withOpacity(0.3),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [primaryColor, primaryColor.withOpacity(0.7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                booking.numberOfRooms.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            booking.guestName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: darkGray,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  booking.roomType,
                                  style: TextStyle(
                                    color: accentColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${DateFormat('MMM dd').format(booking.checkInDate)} - ${DateFormat('MMM dd, yyyy').format(booking.checkOutDate)}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                                Text(
                                  '$nights ${nights == 1 ? 'night' : 'nights'} • ${booking.numberOfGuests} ${booking.numberOfGuests == 1 ? 'guest' : 'guests'}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Total: ₱${booking.totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.red.shade400,
                            iconSize: 28,
                            onPressed: () => _deleteBooking(booking.id),
                          ),
                          isThreeLine: true,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
