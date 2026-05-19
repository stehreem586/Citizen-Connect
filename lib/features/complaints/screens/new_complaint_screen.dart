import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'dart:io';
import 'package:flutter/foundation.dart'; // for kIsWeb
import '../services/category_service.dart';
import '../services/complaint_service.dart';
import '../../../core/providers/firebase_auth_provider.dart';
import '../../../core/providers/mock_data.dart';
import '../../../core/localization/app_localizations.dart';
import 'location_picker.dart';
import '../../../core/utils/ui_utils.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

class NewComplaintScreen extends ConsumerStatefulWidget {
  const NewComplaintScreen({super.key});

  @override
  ConsumerState<NewComplaintScreen> createState() => _NewComplaintScreenState();
}

class _NewComplaintScreenState extends ConsumerState<NewComplaintScreen> {
  int _currentStep = 0;
  bool _isLoading = false;

  // Form Data
  Map<String, dynamic>? _selectedDept;
  Map<String, dynamic>? _selectedCategory;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _addressController = TextEditingController();
  LatLng? _selectedLocation;

  // Data Sources
  List<Map<String, dynamic>> _departments = [];
  List<Map<String, dynamic>> _categories = [];

  // Speech to Text
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _listeningField = ''; // 'title' or 'desc'

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _fetchDepartments();
  }

  Future<void> _fetchDepartments() async {
    final depts = MockDataRepository.getDepartments();
    setState(() {
      _departments = depts
          .map((dept) => {
                'id': dept.id,
                'full_name': dept.name,
                'email': dept.email,
              })
          .toList();
    });
  }

  Future<void> _fetchCategories(String deptId) async {
    final cats = await ref.read(categoryService).getCategoriesByDepartment(deptId);
    setState(() {
      _categories = cats;
      _selectedCategory = null; // Reset category if dept changes
    });
  }

  // --- Voice Logic ---
  Future<void> _listen(TextEditingController controller, String fieldName) async {
    // Check Platform
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
       if (mounted) UiUtils.showError(context, 'Voice input is only supported on Android/iOS devices.');
       return;
    }

    if (!_isListening) {
      // 1. Check Permission Explicitly
      var status = await Permission.microphone.status;
      if (!status.isGranted) {
        status = await Permission.microphone.request();
        if (!status.isGranted) {
          if (mounted) UiUtils.showError(context, 'Microphone permission denied');
          return;
        }
      }

      // 2. Initialize Speech
      bool available = await _speech.initialize(
        onStatus: (status) => print('Speech Status: $status'),
        onError: (errorNotification) {
          print('Speech Error: $errorNotification');
          if (mounted) {
             // specific error handling if needed, or just stop listening UI
             setState(() => _isListening = false);
          }
        },
      );

      if (available) {
        setState(() {
           _isListening = true;
           _listeningField = fieldName;
        });
        
        // 3. Start Listening
        _speech.listen(
          onResult: (val) => setState(() {
            controller.text = val.recognizedWords;
            controller.selection = TextSelection.fromPosition(TextPosition(offset: controller.text.length));
          }),
        );
      } else {
        if (mounted) UiUtils.showError(context, 'Voice recognition not available on this device');
      }
    } else {
      setState(() {
         _isListening = false;
         _listeningField = '';
      });
      _speech.stop();
    }
  }

  void _submit() async {
    if (_selectedDept == null || _selectedCategory == null || _titleController.text.isEmpty) {
      UiUtils.showError(context, 'Please fill all fields');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final currentUser = ref.read(currentUserProvider);
      await ref.read(complaintProvider).createComplaint(
        title: _titleController.text,
        description: _descController.text,
        deptId: _selectedDept!['id'],
        catId: _selectedCategory!['id'],
        address: _addressController.text,
        lat: _selectedLocation?.latitude,
        lng: _selectedLocation?.longitude,
        citizenId: currentUser?.id ?? 'citizen1',
        citizenName: currentUser?.name ?? 'Anonymous',
      );
      if (mounted) {
        UiUtils.showSuccess(context, 'Complaint Submitted!');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        UiUtils.showError(context, 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.translate('new_complaint'))),
      body: Stepper(
        currentStep: _currentStep,
        onStepTapped: (step) {
          // Allow moving back directly. 
          // For moving forward via tap, ensure valid data (optional, but good UX to validate)
          if (step < _currentStep) {
             setState(() => _currentStep = step);
          } else {
            // If they try to jump forward, we could allow it or validate previous steps
            // Let's stick to simple "allow back" as requested.
            // If they want to jump forward, they can use continue button which validates.
            // But if they just edited step 1 and want to go to step 2 (which they already visited), let them.
             setState(() => _currentStep = step);
          }
        },
        onStepContinue: () {
          if (_currentStep == 0 && _selectedDept == null) return;
          if (_currentStep == 1 && _selectedCategory == null) return;
          if (_currentStep == 2 && _titleController.text.isEmpty) return;
          
          if (_currentStep < 3) {
            setState(() => _currentStep += 1);
          } else {
            _submit();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep -= 1);
        },
        steps: [
          Step(
            title: Text(AppLocalizations.of(context)!.translate('select_department')),
            content: DropdownButtonFormField<Map<String, dynamic>>(
              initialValue: _selectedDept,
              hint: Text(AppLocalizations.of(context)!.translate('choose_department')),
              isExpanded: true, // Prevent overflow
              items: _departments.map((dept) {
                return DropdownMenuItem(
                  value: dept,
                  child: Text(
                    dept['full_name'] ?? dept['username'] ?? 'Unknown',
                    overflow: TextOverflow.ellipsis, // Handle long names
                  ),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedDept = val);
                if (val != null) _fetchCategories(val['id']);
              },
            ),
            isActive: _currentStep >= 0,
          ),
          Step(
            title: Text(AppLocalizations.of(context)!.translate('select_category')),
            content: DropdownButtonFormField<Map<String, dynamic>>(
              initialValue: _selectedCategory,
              hint: Text(AppLocalizations.of(context)!.translate('choose_category')),
              isExpanded: true, // Allow dropdown to use full width
              items: _categories.map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(
                    cat['name'],
                    overflow: TextOverflow.ellipsis, // Add ellipsis for long text
                  ),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedCategory = val);
              },
            ),
            isActive: _currentStep >= 1,
          ),
          Step(
            title: Text(AppLocalizations.of(context)!.translate('complaint_details')),
            content: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.translate('title'),
                    suffixIcon: IconButton(
                      icon: Icon(_isListening && _listeningField == 'title' ? Icons.mic : Icons.mic_none),
                      color: _isListening && _listeningField == 'title' ? Colors.red : Colors.grey,
                      onPressed: () => _listen(_titleController, 'title'),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.translate('description'),
                    suffixIcon: IconButton(
                      icon: Icon(_isListening && _listeningField == 'desc' ? Icons.mic : Icons.mic_none),
                      color: _isListening && _listeningField == 'desc' ? Colors.red : Colors.grey,
                      onPressed: () => _listen(_descController, 'desc'),
                    ),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            isActive: _currentStep >= 2,
          ),
          Step(
            title: Text(AppLocalizations.of(context)!.translate('location')),
            content: Column(
              children: [
                TextField(controller: _addressController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.translate('address'))),
                const SizedBox(height: 8),
                ListTile(
                  tileColor: Colors.grey.shade100,
                  leading: Icon(Icons.map, color: Theme.of(context).primaryColor),
                  title: Text(_selectedLocation == null 
                      ? AppLocalizations.of(context)!.translate('tap_to_pick_location') 
                      : AppLocalizations.of(context)!.translate('location_selected')),
                  subtitle: _selectedLocation != null 
                      ? Text('${_selectedLocation!.latitude}, ${_selectedLocation!.longitude}') 
                      : null,
                  onTap: () async {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LocationPicker(
                          onLocationPicked: (loc) => setState(() => _selectedLocation = loc),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            isActive: _currentStep >= 3,
          ),
        ],
      ),
    );
  }
}
