
import 'package:flutter/material.dart';

void main() {
  runApp(const DriflyApp());
}

const Color navy = Color(0xFF07111F);
const Color cardColor = Color(0xFF101E30);
const Color emerald = Color(0xFF10B981);
const Color mutedText = Color(0xFF94A3B8);

class DriflyApp extends StatelessWidget {
  const DriflyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DRIFLY',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: const ColorScheme.dark(
          primary: emerald,
          secondary: Color(0xFF34D399),
          surface: cardColor,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF0B1727),
          hintStyle: const TextStyle(color: mutedText),
          labelStyle: const TextStyle(color: mutedText),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF26394D)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: emerald, width: 1.5),
          ),
        ),
      ),
      home: const JourneyScreen(),
    );
  }
}

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  final driverName = TextEditingController();
  final startLocation = TextEditingController();
  final destination = TextEditingController();
  final mileage = TextEditingController();

  String fuelType = 'PETROL';
  int totalMembers = 2;

  final List<TextEditingController> passengerNames = [];
  final List<TextEditingController> pickupLocations = [];
  final List<TextEditingController> dropLocations = [];

  @override
  void initState() {
    super.initState();
    _updatePassengerFields();
  }

  void _updatePassengerFields() {
    while (passengerNames.length < totalMembers - 1) {
      passengerNames.add(TextEditingController());
      pickupLocations.add(TextEditingController());
      dropLocations.add(TextEditingController());
    }

    while (passengerNames.length > totalMembers - 1) {
      passengerNames.removeLast().dispose();
      pickupLocations.removeLast().dispose();
      dropLocations.removeLast().dispose();
    }
  }

  @override
  void dispose() {
    driverName.dispose();
    startLocation.dispose();
    destination.dispose();
    mileage.dispose();

    for (final controller in passengerNames) {
      controller.dispose();
    }
    for (final controller in pickupLocations) {
      controller.dispose();
    }
    for (final controller in dropLocations) {
      controller.dispose();
    }

    super.dispose();
  }

  Widget sectionHeader(String number, String title, String subtitle,
      IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: emerald.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: emerald.withValues(alpha: 0.35),
              ),
            ),
            child: Icon(icon, color: emerald, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number  $title',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget inputField(
    String label,
    TextEditingController controller, {
    String? hint,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon == null
              ? null
              : Icon(icon, color: emerald, size: 20),
        ),
      ),
    );
  }

  Widget formCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF20364B)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  void _validateForm() {
    final missingFields = <String>[];

    if (driverName.text.trim().isEmpty) {
      missingFields.add('Driver name');
    }

    if (startLocation.text.trim().isEmpty) {
      missingFields.add('Starting location');
    }

    if (destination.text.trim().isEmpty) {
      missingFields.add('Final destination');
    }

    final mileageValue = double.tryParse(mileage.text.trim());

    if (mileageValue == null || mileageValue <= 0) {
      missingFields.add('Valid vehicle mileage');
    }

    for (int i = 0; i < passengerNames.length; i++) {
      if (passengerNames[i].text.trim().isEmpty) {
        missingFields.add('Passenger ${i + 1} name');
      }

      if (pickupLocations[i].text.trim().isEmpty) {
        missingFields.add('Passenger ${i + 1} pickup');
      }

      if (dropLocations[i].text.trim().isEmpty) {
        missingFields.add('Passenger ${i + 1} drop');
      }
    }

    if (missingFields.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF9F3434),
          content: Text(
            'Please complete: ${missingFields.join(', ')}',
          ),
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF087B59),
        content: Text(
          'Journey details validated successfully!',
        ),
      ),
    );
  }

  Widget buildPassengerCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1727),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF26394D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline, color: emerald),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Passenger ${index + 1}  •  User ${index + 2}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const Icon(Icons.circle, color: emerald, size: 8),
            ],
          ),
          const SizedBox(height: 17),
          inputField(
            'Passenger name',
            passengerNames[index],
            icon: Icons.badge_outlined,
          ),
          inputField(
            'Pickup location',
            pickupLocations[index],
            icon: Icons.my_location,
          ),
          inputField(
            'Drop location',
            dropLocations[index],
            icon: Icons.location_on_outlined,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0B1C2E),
              navy,
              Color(0xFF071522),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                children: [
                  // Navigation bar
                  Row(
                    children: [
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          color: emerald.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.route,
                          color: emerald,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Text(
                        'DRIFLY',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: emerald.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: emerald,
                              size: 8,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'SMART MOBILITY',
                              style: TextStyle(
                                fontSize: 10,
                                letterSpacing: 1,
                                color: Color(0xFF9FE8CC),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // Hero section
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(
                        color: emerald.withValues(alpha: 0.3),
                      ),
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF103B35),
                          const Color(0xFF10253A),
                          cardColor,
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: emerald.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text(
                            '✦  SMART FAIR COST SHARING',
                            style: TextStyle(
                              color: Color(0xFF6EE7B7),
                              fontSize: 10,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 19),
                        const Text(
                          'Travel Together.\nShare Fairly.',
                          style: TextStyle(
                            fontSize: 37,
                            height: 1.13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 13),
                        const Text(
                          'Plan shared journeys and calculate fair '
                          'contributions for every member.',
                          style: TextStyle(
                            color: Color(0xFFB2C2D1),
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 21),
                        const Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              color: emerald,
                              size: 17,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Transparent • Smart • Fair',
                              style: TextStyle(
                                color: Color(0xFF9FE8CC),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Driver details
                  formCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionHeader(
                          '01',
                          'Driver Details',
                          'Enter the primary journey organizer.',
                          Icons.person_outline,
                        ),
                        inputField(
                          'Driver name',
                          driverName,
                          hint: 'Enter driver name',
                          icon: Icons.person,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Journey details
                  formCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionHeader(
                          '02',
                          'Journey Details',
                          'Define the main route for your trip.',
                          Icons.route_outlined,
                        ),
                        inputField(
                          'Main starting location',
                          startLocation,
                          hint: 'Where does the journey begin?',
                          icon: Icons.trip_origin,
                        ),
                        inputField(
                          'Final destination',
                          destination,
                          hint: 'Where does the journey end?',
                          icon: Icons.location_on,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Vehicle details
                  formCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionHeader(
                          '03',
                          'Vehicle Details',
                          'Provide vehicle information for fuel calculation.',
                          Icons.directions_car_outlined,
                        ),
                        inputField(
                          'Vehicle mileage (km per litre)',
                          mileage,
                          hint: 'Example: 40',
                          icon: Icons.speed,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        const Text(
                          'Fuel type',
                          style: TextStyle(
                            color: mutedText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 9),
                        DropdownButtonFormField<String>(
                          initialValue: fuelType,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(
                              Icons.local_gas_station,
                              color: emerald,
                            ),
                          ),
                          dropdownColor: cardColor,
                          items: const [
                            DropdownMenuItem(
                              value: 'PETROL',
                              child: Text('Petrol'),
                            ),
                            DropdownMenuItem(
                              value: 'DIESEL',
                              child: Text('Diesel'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => fuelType = value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Members
                  formCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionHeader(
                          '04',
                          'Journey Members',
                          'Add everyone travelling in the vehicle.',
                          Icons.groups_outlined,
                        ),
                        const Text(
                          'Total members (including driver)',
                          style: TextStyle(
                            color: mutedText,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<int>(
                          initialValue: totalMembers,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(
                              Icons.people_alt_outlined,
                              color: emerald,
                            ),
                          ),
                          dropdownColor: cardColor,
                          items: List.generate(
                            7,
                            (index) => DropdownMenuItem(
                              value: index + 1,
                              child: Text(
                                '${index + 1} members',
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                totalMembers = value;
                                _updatePassengerFields();
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 17),

                        // Driver card
                        buildMemberTile(
                          'User 1 — Driver',
                          'Included throughout the journey',
                          Icons.drive_eta,
                        ),

                        const SizedBox(height: 14),

                        // Dynamic passenger cards
                        for (int i = 0;
                            i < passengerNames.length;
                            i++)
                          buildPassengerCard(i),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Expense information
                  formCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionHeader(
                          '05',
                          'Automatic Expense Retrieval',
                          'Expense information will come from providers.',
                          Icons.receipt_long_outlined,
                        ),
                        expenseTile(
                          Icons.local_gas_station,
                          'Fuel price',
                          'Retrieved automatically',
                        ),
                        const Divider(color: Color(0xFF26394D)),
                        expenseTile(
                          Icons.toll_outlined,
                          'Toll charges',
                          'Retrieved automatically',
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: const Color(0xFF332B18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF725B2B),
                            ),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Color(0xFFFBBF24),
                                size: 19,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'If automatic provider data is '
                                  'unavailable, calculation will stop. '
                                  'No manual fallback.',
                                  style: TextStyle(
                                    color: Color(0xFFE9D6A2),
                                    fontSize: 12,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Validation button
                  SizedBox(
                    height: 57,
                    child: FilledButton.icon(
                      onPressed: _validateForm,
                      style: FilledButton.styleFrom(
                        backgroundColor: emerald,
                        foregroundColor: const Color(0xFF031A14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text(
                        'Validate Journey Details',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Center(
                    child: Text(
                      'DRIFLY  •  Smart Fair Cost Sharing',
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildMemberTile(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1727),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF26394D)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: emerald,
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget expenseTile(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, color: emerald, size: 22),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.autorenew,
            color: emerald,
            size: 19,
          ),
        ],
      ),
    );
  }
}
