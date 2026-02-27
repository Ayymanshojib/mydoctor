import 'package:flutter/material.dart';
import '../models/doctor_model.dart';
import '../services/doctor_service.dart';
import '../theme/app_theme.dart';

class AddEditDoctorScreen extends StatefulWidget {
  final Doctor? doctor; // null = add, non-null = edit
  const AddEditDoctorScreen({super.key, this.doctor});

  @override
  State<AddEditDoctorScreen> createState() => _AddEditDoctorScreenState();
}

class _AddEditDoctorScreenState extends State<AddEditDoctorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name,
      _hospital,
      _location,
      _about,
      _phone,
      _email,
      _fee,
      _experience,
      _reviewCount,
      _rating;
  String _city = cityList.first;
  String _specialty = specialtyList.first;
  String _emoji = emojiOptions.first;
  bool _isAvailable = true;
  List<String> _selectedDays = [];
  bool _isLoading = false;

  bool get isEditing => widget.doctor != null;

  @override
  void initState() {
    super.initState();
    final d = widget.doctor;
    _name = TextEditingController(text: d?.name ?? '');
    _hospital = TextEditingController(text: d?.hospital ?? '');
    _location = TextEditingController(text: d?.location ?? '');
    _about = TextEditingController(text: d?.about ?? '');
    _phone = TextEditingController(text: d?.phone ?? '');
    _email = TextEditingController(text: d?.email ?? '');
    _fee = TextEditingController(
      text: d != null ? d.consultFee.toString() : '0',
    );
    _experience = TextEditingController(
      text: d != null ? d.experience.toString() : '',
    );
    _reviewCount = TextEditingController(
      text: d != null ? d.reviewCount.toString() : '0',
    );
    _rating = TextEditingController(
      text: d != null ? d.rating.toString() : '4.5',
    );
    if (d != null) {
      _city = d.city;
      _specialty = d.specialty;
      _emoji = d.avatarEmoji;
      _isAvailable = d.isAvailable;
      _selectedDays = List<String>.from(d.availableDays);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _hospital,
      _location,
      _about,
      _phone,
      _email,
      _fee,
      _experience,
      _reviewCount,
      _rating,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDays.isEmpty) {
      _showSnack('Select at least one available day', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    try {
      final data = {
        'name': _name.text.trim(),
        'specialty': _specialty,
        'hospital': _hospital.text.trim(),
        'location': _location.text.trim(),
        'city': _city,
        'about': _about.text.trim(),
        'phone': _phone.text.trim(),
        'email': _email.text.trim(),
        'consultFee': double.tryParse(_fee.text) ?? 0,
        'experience': int.tryParse(_experience.text) ?? 0,
        'reviewCount': int.tryParse(_reviewCount.text) ?? 0,
        'rating': double.tryParse(_rating.text) ?? 4.5,
        'isAvailable': _isAvailable,
        'availableDays': _selectedDays,
        'avatarEmoji': _emoji,
      };
      if (isEditing) {
        await DoctorService.updateDoctor(widget.doctor!.id, data);
        if (!mounted) return;
        _showSnack('Doctor updated successfully');
      } else {
        await DoctorService.addDoctor(data);
        if (!mounted) return;
        _showSnack('Doctor added successfully');
      }
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showSnack('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Doctor' : 'Add New Doctor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _save,
              child: Text(
                isEditing ? 'Update' : 'Save',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Avatar emoji picker ──
            _sectionTitle('Doctor Avatar'),
            const SizedBox(height: 10),
            Row(
              children: emojiOptions
                  .map(
                    (e) => GestureDetector(
                      onTap: () => setState(() => _emoji = e),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 12),
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: _emoji == e
                              ? AppColors.adminGradient
                              : null,
                          color: _emoji == e ? null : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _emoji == e
                                ? Colors.transparent
                                : Colors.grey.shade200,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 20),
            _sectionTitle('Basic Information'),
            const SizedBox(height: 12),
            _buildField(
              _name,
              'Full Name *',
              Icons.person_outline,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown(
                    'Specialty *',
                    _specialty,
                    specialtyList,
                    (v) => setState(() => _specialty = v!),
                    Icons.medical_services_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDropdown(
                    'City *',
                    _city,
                    cityList,
                    (v) => setState(() => _city = v!),
                    Icons.location_city_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildField(
              _hospital,
              'Hospital Name *',
              Icons.local_hospital_outlined,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              _location,
              'Area / Location *',
              Icons.place_outlined,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),

            const SizedBox(height: 20),
            _sectionTitle('Professional Details'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    _experience,
                    'Experience (yrs) *',
                    Icons.workspace_premium_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildField(
                    _rating,
                    'Rating (0-5)',
                    Icons.star_outline_rounded,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    _reviewCount,
                    'Review Count',
                    Icons.rate_review_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildField(
                    _fee,
                    'Consult Fee (₹)',
                    Icons.payments_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildField(
              _phone,
              'Phone Number',
              Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _buildField(
              _email,
              'Email Address',
              Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            _buildField(
              _about,
              'About / Bio *',
              Icons.info_outline_rounded,
              maxLines: 4,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),

            const SizedBox(height: 20),
            _sectionTitle('Availability'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Currently Available',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const Spacer(),
                      Switch(
                        value: _isAvailable,
                        activeColor: AppColors.success,
                        onChanged: (v) => setState(() => _isAvailable = v),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Available Days',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: weekDays.map((day) {
                      final sel = _selectedDays.contains(day);
                      return GestureDetector(
                        onTap: () => setState(
                          () => sel
                              ? _selectedDays.remove(day)
                              : _selectedDays.add(day),
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: sel
                                ? AppColors.primary
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: sel
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Text(
                            day,
                            style: TextStyle(
                              color: sel ? Colors.white : Colors.grey.shade500,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.adminGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    isEditing ? '✅  Update Doctor' : '➕  Add Doctor',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
    text,
    style: const TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 16,
      color: AppColors.textDark,
    ),
  );

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        labelStyle: const TextStyle(color: AppColors.textMid, fontSize: 14),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    void Function(String?) onChanged,
    IconData icon,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        labelStyle: const TextStyle(color: AppColors.textMid, fontSize: 14),
      ),
      items: items
          .map(
            (i) => DropdownMenuItem(
              value: i,
              child: Text(i, style: const TextStyle(fontSize: 13)),
            ),
          )
          .toList(),
      style: const TextStyle(color: AppColors.textDark, fontSize: 14),
      dropdownColor: Colors.white,
    );
  }
}
