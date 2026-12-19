
import 'package:flutter/material.dart';

void main() {
  runApp(const DriflyApp());
}

class DriflyApp extends StatelessWidget {
  const DriflyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DRIFLY',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16865D),
        ),
        useMaterial3: true,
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

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF16865D)),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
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
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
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
          content: Text(
            'Missing: ${missingFields.join(', ')}',
          ),
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'All journey details validated successfully!',
        ),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DRIFLY',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Smart Fair Cost Sharing',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Plan your shared journey and calculate a fair contribution.',
                  style: TextStyle(color: Colors.grey),
                ),

                sectionTitle('Driver Details', Icons.person),
                inputField('Driver name', driverName),

                sectionTitle('Journey Details', Icons.route),
                inputField('Main starting location', startLocation),
                inputField('Final destination', destination),

                sectionTitle('Vehicle Details', Icons.directions_car),
                inputField(
                  'Vehicle mileage (km per litre)',
                  mileage,
                  hint: 'Example: 40',
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),

                const Text(
                  'Fuel type',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  value: fuelType,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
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

                sectionTitle('Journey Members', Icons.groups),

                const Text(
                  'Total members (including driver)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),

                DropdownButtonFormField<int>(
                  value: totalMembers,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: List.generate(
                    7,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('${index + 1} members'),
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

                const SizedBox(height: 12),

                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.drive_eta,
                      color: Color(0xFF16865D),
                    ),
                    title: const Text('User 1 — Driver'),
                    subtitle: const Text(
                      'Included in the total member count.',
                    ),
                  ),
                ),

                for (int i = 0;
                    i < passengerNames.length;
                    i++) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Passenger ${i + 1} — User ${i + 2}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          inputField(
                            'Passenger name',
                            passengerNames[i],
                          ),
                          inputField(
                            'Pickup location',
                            pickupLocations[i],
                          ),
                          inputField(
                            'Drop location',
                            dropLocations[i],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                sectionTitle(
                  'Automatic Expense Retrieval',
                  Icons.receipt_long,
                ),

                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fuel price: Retrieved automatically',
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Toll charges: Retrieved automatically',
                        ),
                        SizedBox(height: 8),
                        Text(
                          'If provider data is unavailable, '
                          'calculation will stop and display an error. '
                          'No manual fallback.',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                FilledButton.icon(
                  onPressed: _validateForm,
                  icon: const Icon(Icons.calculate),
                  label: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'Validate Journey Details',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
