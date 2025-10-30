// lib/add_property_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'add_property_provider.dart';

class AddPropertyScreen extends ConsumerStatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  ConsumerState<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends ConsumerState<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
   // Text Controllers
  final _propertyNameController = TextEditingController();
  final _developerNameController = TextEditingController();
  final _rentController = TextEditingController();
  final _priceController = TextEditingController();
  final _handoverController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // State for Dropdowns
  String? _selectedPropertyType;
  String? _selectedMarket;
  String? _selectedRentFrequency;
  String? _selectedBedrooms;
  String? _selectedBathrooms;
  String? _selectedFurnishing;
  String? _selectedCity;
  String? _selectedLocation;
  String? _selectedViews;
  String? _selectedAmenities;

 // --- Dummy Data for Dropdowns ---
  final List<String> _propertyTypes = ['Apartment', 'Villa', 'Townhouse'];
  final List<String> _markets = ['Primary', 'Secondary'];
  final List<String> _rentFrequencies = ['Monthly', 'Quarterly', 'Yearly'];
  final List<String> _bedroomOptions = ['Studio', '1', '2', '3', '4+'];
  final List<String> _bathroomOptions = ['1', '2', '3', '4', '5+'];
  final List<String> _furnishingOptions = ['Furnished', 'Unfurnished', 'Partly Furnished'];
  final List<String> _cityOptions = ['Dubai', 'Abu Dhabi', 'Sharjah'];
  final List<String> _locationOptions = ['Downtown Dubai', 'Dubai Marina', 'Palm Jumeirah'];
  final List<String> _viewOptions = ['Sea View', 'Burj Khalifa View', 'Community View'];
  final List<String> _amenityOptions = ['Pool', 'Gym', 'Parking', 'Security'];



  @override
  void dispose() {
    _propertyNameController.dispose();
    _developerNameController.dispose();
    _rentController.dispose();
    _priceController.dispose();
    _handoverController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
  
 void _onSave() {
    if (_formKey.currentState!.validate()) {
      final mode = ref.read(propertyModeProvider);
      
      final newProperty = NewProperty(
        mode: mode,
        propertyName: _propertyNameController.text,
        developerName: _developerNameController.text,
        propertyType: _selectedPropertyType,
        market: _selectedMarket,
        noOfBedrooms: _selectedBedrooms,
        noOfBathrooms: _selectedBathrooms,
        furnishing: _selectedFurnishing,
        city: _selectedCity,
        location: _selectedLocation,
        viewsFromProperty: _selectedViews,
        amenities: _selectedAmenities,
        rent: mode == PropertyMode.rental ? _rentController.text : null,
        rentFrequency: mode == PropertyMode.rental ? _selectedRentFrequency : null,
        price: mode == PropertyMode.offPlan ? _priceController.text : null,
        handover: mode == PropertyMode.offPlan && _handoverController.text.isNotEmpty
            ? DateFormat('yyyy-MM-dd').parse(_handoverController.text)
            : null,
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
      );

      ref.read(addPropertyProvider.notifier).save(newProperty).then((_) {
        final state = ref.read(addPropertyProvider);
        if (mounted && state is! AsyncError) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Property Saved!'), backgroundColor: Colors.green),
          );
          context.pop();
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fix the errors in the form.'), backgroundColor: Colors.red),
      );
    }
  }

  void _clearForm() {
    _formKey.currentState?.reset(); // Resets validation state
    _propertyNameController.clear();
    _developerNameController.clear();
    _rentController.clear();
    _priceController.clear();
    _handoverController.clear();
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    
    // Reset all dropdowns
    setState(() {
      _selectedPropertyType = null;
      _selectedMarket = null;
      _selectedRentFrequency = null;
      _selectedBedrooms = null;
      _selectedBathrooms = null;
      _selectedFurnishing = null;
      _selectedCity = null;
      _selectedLocation = null;
      _selectedViews = null;
      _selectedAmenities = null;
    });
  }

  @override
  Widget build(BuildContext context) {

        ref.listen<PropertyMode>(propertyModeProvider, (previous, next) {
      if (previous != next) {
        _clearForm();
      }
    });


    final selectedMode = ref.watch(propertyModeProvider);
    final addPropertyState = ref.watch(addPropertyProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text('Add', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120), // Padding for save button
              children: [
                _buildModeSelector(selectedMode),
                const SizedBox(height: 24),
                
               _buildSectionHeader('Property Details'),
                _CustomTextField(controller: _propertyNameController, label: 'Property Name'),
                _CustomTextField(controller: _developerNameController, label: 'Developer Name'),
                _CustomDropdownField(label: 'Property Type', value: _selectedPropertyType, items: _propertyTypes, onChanged: (v) => setState(() => _selectedPropertyType = v)),
                _CustomDropdownField(label: 'Market', value: _selectedMarket, items: _markets, onChanged: (v) => setState(() => _selectedMarket = v)),

                // --- Dynamic Fields based on Mode ---
                if (selectedMode == PropertyMode.rental) ..._buildRentalFields(),
                if (selectedMode == PropertyMode.offPlan) ..._buildOffPlanFields(),

                 _CustomDropdownField(label: 'No of Bedrooms', value: _selectedBedrooms, items: _bedroomOptions, onChanged: (v) => setState(() => _selectedBedrooms = v)),
                _CustomDropdownField(label: 'No of Bathrooms', value: _selectedBathrooms, items: _bathroomOptions, onChanged: (v) => setState(() => _selectedBathrooms = v)),
                _CustomDropdownField(label: 'Furnishing', value: _selectedFurnishing, items: _furnishingOptions, onChanged: (v) => setState(() => _selectedFurnishing = v)),
                _CustomDropdownField(label: 'City', value: _selectedCity, items: _cityOptions, onChanged: (v) => setState(() => _selectedCity = v)),
                _CustomDropdownField(label: 'Location', value: _selectedLocation, items: _locationOptions, onChanged: (v) => setState(() => _selectedLocation = v)),
                _CustomDropdownField(label: 'Views From Property', value: _selectedViews, items: _viewOptions, onChanged: (v) => setState(() => _selectedViews = v)),
                _CustomDropdownField(label: 'Amenities', value: _selectedAmenities, items: _amenityOptions, onChanged: (v) => setState(() => _selectedAmenities = v)),
                
                const SizedBox(height: 24),
                _buildSectionHeader(selectedMode == PropertyMode.rental ? 'Tenant Details' : 'Owner Details'),
                _CustomTextField(controller: _nameController, label: 'Name'),
                _CustomTextField(controller: _emailController, label: 'Email Id', validator: _validateEmail),
                _CustomTextField(controller: _phoneController, label: 'Phone No', isPhone: true),
              ],
            ),
          ),
          _buildSaveButton(addPropertyState.isLoading),
        ],
      ),
    );
  }

  List<Widget> _buildRentalFields() {
    return [
      _CustomTextField(controller: _rentController, label: 'Rent', keyboardType: TextInputType.number),
      _CustomDropdownField(label: 'Rent Frequency', value: _selectedRentFrequency, items: _rentFrequencies, onChanged: (v) => setState(() => _selectedRentFrequency = v)),
    ];
  }

  List<Widget> _buildOffPlanFields() {
    return [
      _CustomTextField(controller: _priceController, label: 'Price', keyboardType: TextInputType.number),
      _CustomDatePickerField(controller: _handoverController, label: 'Handover'),
    ];
  }
  
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email cannot be empty.';
    final emailRegex = RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    if (!emailRegex.hasMatch(value)) return 'Please enter a valid email.';
    return null;
  }

  Widget _buildModeSelector(PropertyMode selectedMode) {
    return Row(
      children: [
        _ModeChip(
          label: 'Rental',
          isSelected: selectedMode == PropertyMode.rental,
          onTap: () => ref.read(propertyModeProvider.notifier).state = PropertyMode.rental,
        ),
        const SizedBox(width: 12),
        _ModeChip(
          label: 'Off Plan',
          isSelected: selectedMode == PropertyMode.offPlan,
          onTap: () => ref.read(propertyModeProvider.notifier).state = PropertyMode.offPlan,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(title, style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSaveButton(bool isLoading) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        color: Colors.black,
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isLoading ? null : _onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.yellow[700],
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          child: isLoading
              ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.black))
              : Text('Save', style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

// --- Reusable Custom Widgets ---

class _ModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _ModeChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.yellow[700] : Colors.grey[900],
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(label, textAlign: TextAlign.center, style: GoogleFonts.inter(color: isSelected ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

class _CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final bool isPhone;
  final String? Function(String?)? validator;

  const _CustomTextField({required this.controller, required this.label, this.keyboardType, this.isPhone = false, this.validator});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(color: Colors.grey[400])),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white),
            validator: validator ?? (value) => (value == null || value.isEmpty) ? '$label cannot be empty.' : null,
            decoration: InputDecoration(
              hintText: 'Enter',
              hintStyle: TextStyle(color: Colors.grey[700]),
              prefixIcon: isPhone ? const Padding(padding: EdgeInsets.only(left: 12.0, top: 12.0), child: Text('+971 | ', style: TextStyle(color: Colors.white, fontSize: 16))) : null,
              filled: true,
              fillColor: Colors.grey[900],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[800]!)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[800]!)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.yellow)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomDropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final void Function(String?) onChanged;
  // UPDATED: Add a hint parameter
  final String hint;

  const _CustomDropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    // UPDATED: Make the hint optional with a default value
    this.hint = 'Select',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(color: Colors.grey[400])),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
         
            hint: Text(hint, style: TextStyle(color: Colors.grey[700])),
            value: value,
            items: items.map((String item) => DropdownMenuItem<String>(value: item, child: Text(item))).toList(),
            onChanged: onChanged,
            validator: (value) => (value == null) ? 'Please make a selection.' : null,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[900],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[800]!)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[800]!)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.yellow)),
            ),
            dropdownColor: Colors.grey[900],
          ),
        ],
      ),
    );
  }
}

class _CustomDatePickerField extends StatelessWidget {
    final TextEditingController controller;
    final String label;

    const _CustomDatePickerField({required this.controller, required this.label});

    Future<void> _selectDate(BuildContext context) async {
        final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2101),
        );
        if (picked != null) {
            controller.text = "${picked.toLocal()}".split(' ')[0]; // Format as YYYY-MM-DD
        }
    }
    
    @override
    Widget build(BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  Text(label, style: GoogleFonts.inter(color: Colors.grey[400])),
                  const SizedBox(height: 8),
                  TextFormField(
                      controller: controller,
                      readOnly: true,
                      onTap: () => _selectDate(context),
                      style: const TextStyle(color: Colors.white),
                      validator: (value) => (value == null || value.isEmpty) ? '$label cannot be empty.' : null,
                      decoration: InputDecoration(
                          hintText: 'Hand Over',
                          hintStyle: TextStyle(color: Colors.grey[700]),
                          suffixIcon: const Icon(Icons.calendar_today, color: Colors.grey),
                          filled: true,
                          fillColor: Colors.grey[900],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[800]!)),
                      ),
                  ),
              ],
          ),
      );
    }
}

