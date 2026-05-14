import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/parcel_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/theme_constants.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common/loading_overlay.dart';

class AddEditParcelScreen extends StatefulWidget {
  final ParcelModel? parcel;

  const AddEditParcelScreen({super.key, this.parcel});

  @override
  State<AddEditParcelScreen> createState() => _AddEditParcelScreenState();
}

class _AddEditParcelScreenState extends State<AddEditParcelScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _trackingCtrl;
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _recipientNameCtrl;
  late final TextEditingController _recipientPhoneCtrl;
  late final TextEditingController _recipientAddressCtrl;
  late final TextEditingController _carrierCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _categoryCtrl;
  late String _selectedStatus;
  bool _isLoading = false;

  bool get isEditing => widget.parcel != null;

  @override
  void initState() {
    super.initState();
    final p = widget.parcel;
    _trackingCtrl = TextEditingController(text: p?.trackingNumber ?? '');
    _barcodeCtrl = TextEditingController(text: p?.barcode ?? '');
    _recipientNameCtrl = TextEditingController(text: p?.recipientName ?? '');
    _recipientPhoneCtrl = TextEditingController(text: p?.recipientPhone ?? '');
    _recipientAddressCtrl = TextEditingController(text: p?.recipientAddress ?? '');
    _carrierCtrl = TextEditingController(text: p?.carrier ?? '');
    _notesCtrl = TextEditingController(text: p?.notes ?? '');
    _weightCtrl = TextEditingController(text: p?.weight ?? '');
    _categoryCtrl = TextEditingController(text: p?.category ?? '');
    _selectedStatus = p?.status ?? AppConstants.parcelStatuses.first;
  }

  @override
  void dispose() {
    _trackingCtrl.dispose();
    _barcodeCtrl.dispose();
    _recipientNameCtrl.dispose();
    _recipientPhoneCtrl.dispose();
    _recipientAddressCtrl.dispose();
    _carrierCtrl.dispose();
    _notesCtrl.dispose();
    _weightCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      message: isEditing ? 'Updating parcel...' : 'Adding parcel...',
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Edit Parcel' : 'Add Parcel'),
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _submit,
              child: Text(isEditing ? 'Save' : 'Add',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionHeader('Tracking Info'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _trackingCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tracking Number *',
                  prefixIcon: Icon(Icons.qr_code_scanner_rounded),
                ),
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _barcodeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Barcode (optional)',
                  prefixIcon: Icon(Icons.barcode_reader),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: AppConstants.parcelStatuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedStatus = v);
                },
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Recipient'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipientNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Recipient Name *',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipientPhoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Phone (optional)',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipientAddressCtrl,
                decoration: const InputDecoration(
                  labelText: 'Address (optional)',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                maxLines: 2,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Shipment Details'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _carrierCtrl,
                decoration: const InputDecoration(
                  labelText: 'Carrier',
                  prefixIcon: Icon(Icons.local_shipping_outlined),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _weightCtrl,
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  prefixIcon: Icon(Icons.scale_outlined),
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Notes'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  prefixIcon: Icon(Icons.notes_rounded),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: _isLoading ? null : _submit,
              child: Text(isEditing ? 'Save Changes' : 'Add Parcel'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: ThemeConstants.textSecondary,
        letterSpacing: 0.8,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'trackingNumber': _trackingCtrl.text.trim(),
      'barcode': _barcodeCtrl.text.trim(),
      'recipientName': _recipientNameCtrl.text.trim(),
      'recipientPhone': _recipientPhoneCtrl.text.trim(),
      'recipientAddress': _recipientAddressCtrl.text.trim(),
      'status': _selectedStatus,
      'carrier': _carrierCtrl.text.trim(),
      'notes': _notesCtrl.text.trim(),
      'weight': _weightCtrl.text.trim(),
      'category': _categoryCtrl.text.trim(),
    };

    final provider = context.read<AppProvider>();
    final ok = isEditing
        ? await provider.updateParcel(widget.parcel!.id, data)
        : await provider.addParcel(data);

    if (mounted) {
      setState(() => _isLoading = false);
      if (ok) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isEditing ? 'Parcel updated' : 'Parcel added'),
          backgroundColor: ThemeConstants.successColor,
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Operation failed. Check your connection.'),
          backgroundColor: ThemeConstants.errorColor,
        ));
      }
    }
  }
}
