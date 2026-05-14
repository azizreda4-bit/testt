import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/theme_constants.dart';
import '../../providers/app_provider.dart';
import '../../../data/models/parcel_model.dart';
import '../parcels/parcel_detail_screen.dart';
import '../parcels/add_edit_parcel_screen.dart';

class OcrScreen extends StatefulWidget {
  const OcrScreen({super.key});

  @override
  State<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends State<OcrScreen> {
  final TextRecognizer _recognizer =
      TextRecognizer(script: TextRecognitionScript.latin);
  final ImagePicker _picker = ImagePicker();

  File? _imageFile;
  bool _isProcessing = false;
  String? _recognizedText;
  List<String> _candidates = [];
  String? _selectedTracking;
  ParcelModel? _foundParcel;

  // Regex patterns for common tracking number formats
  static final _trackingPatterns = [
    RegExp(r'\b[A-Z]{2}\d{9}[A-Z]{2}\b'), // Universal postal
    RegExp(r'\b1Z[A-Z0-9]{16}\b'),          // UPS
    RegExp(r'\b\d{12}\b'),                   // FedEx
    RegExp(r'\b\d{20,22}\b'),                // USPS/DHL long
    RegExp(r'\b[A-Z0-9]{8,25}\b'),           // Generic alphanumeric
  ];

  @override
  void dispose() {
    _recognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: Colors.black,
      child: Column(
        children: [
          Expanded(
            child: _imageFile == null
                ? _buildEmptyState(context)
                : _buildImagePreview(),
          ),
          _buildBottomPanel(context, theme),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.document_scanner_outlined,
                size: 64, color: Colors.white54),
          ),
          const SizedBox(height: 24),
          const Text(
            'OCR Tracking Detection',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Take a photo or pick an image containing a tracking number',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 13, fontFamily: 'Inter'),
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSourceButton(
                icon: Icons.camera_alt_rounded,
                label: 'Camera',
                onTap: () => _pickImage(ImageSource.camera),
              ),
              const SizedBox(width: 20),
              _buildSourceButton(
                icon: Icons.photo_library_rounded,
                label: 'Gallery',
                onTap: () => _pickImage(ImageSource.gallery),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSourceButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: ThemeConstants.primaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: ThemeConstants.primaryLight, width: 1.5),
            ),
            child: Icon(icon, color: ThemeConstants.primaryLight, size: 32),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13, fontFamily: 'Inter'),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(_imageFile!, fit: BoxFit.contain),
        if (_isProcessing)
          Container(
            color: Colors.black54,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Recognizing text...',
                    style: TextStyle(color: Colors.white, fontFamily: 'Inter'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomPanel(BuildContext context, ThemeData theme) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_imageFile == null) ...[
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded, size: 18),
                    label: const Text('Take Photo'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
          ] else ...[
            if (_candidates.isNotEmpty) ...[
              const Text(
                'Detected tracking numbers:',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _candidates.map((c) => GestureDetector(
                  onTap: () => _selectCandidate(c),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _selectedTracking == c
                          ? ThemeConstants.primaryColor
                          : ThemeConstants.primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: ThemeConstants.primaryColor.withOpacity(0.4),
                      ),
                    ),
                    child: Text(
                      c,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _selectedTracking == c
                            ? Colors.white
                            : ThemeConstants.primaryColor,
                      ),
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 12),
            ] else if (_recognizedText != null && !_isProcessing) ...[
              const Text(
                'No tracking numbers detected.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: ThemeConstants.textSecondary,
                  fontSize: 13,
                ),
              ),
              if (_recognizedText!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Raw text: ${_recognizedText!.substring(0, _recognizedText!.length.clamp(0, 100))}...',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: ThemeConstants.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],

            if (_foundParcel != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ThemeConstants.successColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(ThemeConstants.radiusSM),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2_rounded,
                        color: ThemeConstants.successColor, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Found: ${_foundParcel!.recipientName} — ${_foundParcel!.status}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: ThemeConstants.successColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      child: const Text('New Scan'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ParcelDetailScreen(parcel: _foundParcel!),
                        ),
                      ),
                      child: const Text('View Parcel'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('New Scan'),
                    ),
                  ),
                  if (_selectedTracking != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _lookupSelected,
                        icon: const Icon(Icons.search_rounded, size: 16),
                        label: const Text('Look Up'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final xfile = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1920,
      );
      if (xfile == null) return;

      setState(() {
        _imageFile = File(xfile.path);
        _isProcessing = true;
        _recognizedText = null;
        _candidates = [];
        _selectedTracking = null;
        _foundParcel = null;
      });

      await _processImage(File(xfile.path));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: ThemeConstants.errorColor,
        ));
      }
    }
  }

  Future<void> _processImage(File file) async {
    try {
      final inputImage = InputImage.fromFile(file);
      final recognized = await _recognizer.processImage(inputImage);
      final text = recognized.text;

      final candidates = <String>{};
      for (final pattern in _trackingPatterns) {
        final matches = pattern.allMatches(text);
        for (final match in matches) {
          final v = match.group(0)!;
          if (v.length >= 8) candidates.add(v);
        }
      }

      if (mounted) {
        setState(() {
          _recognizedText = text;
          _candidates = candidates.toList();
          _selectedTracking = candidates.isNotEmpty ? candidates.first : null;
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _selectCandidate(String value) {
    setState(() {
      _selectedTracking = value;
      _foundParcel = null;
    });
  }

  Future<void> _lookupSelected() async {
    if (_selectedTracking == null) return;
    setState(() => _isProcessing = true);
    final parcel = await context.read<AppProvider>().searchParcel(_selectedTracking!);
    if (mounted) {
      setState(() {
        _foundParcel = parcel;
        _isProcessing = false;
      });
    }
  }

  void _reset() {
    setState(() {
      _imageFile = null;
      _recognizedText = null;
      _candidates = [];
      _selectedTracking = null;
      _foundParcel = null;
      _isProcessing = false;
    });
  }
}
