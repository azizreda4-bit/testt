import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/theme_constants.dart';
import '../../providers/app_provider.dart';
import '../../../data/models/parcel_model.dart';
import '../parcels/parcel_detail_screen.dart';
import '../parcels/add_edit_parcel_screen.dart';
import 'ocr_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  MobileScannerController? _scannerController;
  bool _isProcessing = false;
  bool _flashOn = false;
  bool _frontCamera = false;
  String? _lastScanned;
  ParcelModel? _foundParcel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initScanner();
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _lastScanned = null;
          _foundParcel = null;
          _isProcessing = false;
        });
        if (_tabController.index == 0) {
          _scannerController?.start();
        } else {
          _scannerController?.stop();
        }
      }
    });
  }

  void _initScanner() {
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: _frontCamera ? CameraFacing.front : CameraFacing.back,
      torchEnabled: _flashOn,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scanner', style: TextStyle(color: Colors.white)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: ThemeConstants.primaryLight,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(icon: Icon(Icons.qr_code_scanner_rounded), text: 'Barcode'),
            Tab(icon: Icon(Icons.text_snippet_outlined), text: 'OCR / Text'),
          ],
        ),
        actions: [
          if (_tabController.index == 0) ...[
            IconButton(
              icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white),
              onPressed: () {
                setState(() => _flashOn = !_flashOn);
                _scannerController?.toggleTorch();
              },
            ),
            IconButton(
              icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white),
              onPressed: () {
                setState(() => _frontCamera = !_frontCamera);
                _scannerController?.switchCamera();
              },
            ),
          ],
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildBarcodeScanner(),
          const OcrScreen(),
        ],
      ),
    );
  }

  Widget _buildBarcodeScanner() {
    return Stack(
      children: [
        // Camera view
        MobileScanner(
          controller: _scannerController,
          onDetect: _onBarcodeDetected,
        ),

        // Scanner overlay
        _ScannerOverlay(),

        // Result panel at bottom
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _buildResultPanel(),
        ),

        // Processing indicator
        if (_isProcessing)
          Positioned.fill(
            child: Container(
              color: Colors.black38,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 12),
                    Text(
                      'Looking up parcel...',
                      style: TextStyle(color: Colors.white, fontFamily: 'Inter'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResultPanel() {
    if (_lastScanned == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black87, Colors.transparent],
          ),
        ),
        child: const Text(
          'Point camera at barcode or QR code',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontFamily: 'Inter', fontSize: 14),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ThemeConstants.successColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: ThemeConstants.successColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Scanned',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: ThemeConstants.textSecondary,
                      ),
                    ),
                    Text(
                      _lastScanned!,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_foundParcel != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ThemeConstants.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(ThemeConstants.radiusSM),
              ),
              child: Row(
                children: [
                  const Icon(Icons.inventory_2_rounded,
                      size: 16, color: ThemeConstants.primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Found: ${_foundParcel!.recipientName} — ${_foundParcel!.status}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: ThemeConstants.primaryColor,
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
                    onPressed: _resetScanner,
                    child: const Text('Scan Again'),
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
            Text(
              'No parcel found for this barcode.',
              style: TextStyle(
                color: Colors.grey[600],
                fontFamily: 'Inter',
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _resetScanner,
                    child: const Text('Scan Again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddEditParcelScreen(
                          parcel: null,
                        ),
                      ),
                    ).then((_) => _resetScanner()),
                    child: const Text('Add Parcel'),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final value = barcodes.first.rawValue;
    if (value == null || value == _lastScanned) return;

    setState(() {
      _isProcessing = true;
      _lastScanned = value;
    });

    _scannerController?.stop();

    final parcel = await context.read<AppProvider>().searchParcel(value);

    if (mounted) {
      setState(() {
        _foundParcel = parcel;
        _isProcessing = false;
      });
    }
  }

  void _resetScanner() {
    setState(() {
      _lastScanned = null;
      _foundParcel = null;
      _isProcessing = false;
    });
    _scannerController?.start();
  }
}

class _ScannerOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanAreaSize = size.width * 0.7;

    return CustomPaint(
      size: Size(size.width, size.height),
      painter: _OverlayPainter(scanAreaSize: scanAreaSize),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final double scanAreaSize;

  _OverlayPainter({required this.scanAreaSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black54;
    final centerX = size.width / 2;
    final centerY = size.height * 0.4;
    final left = centerX - scanAreaSize / 2;
    final top = centerY - scanAreaSize / 2;
    final rect = Rect.fromLTWH(left, top, scanAreaSize, scanAreaSize);

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12))),
      ),
      paint,
    );

    // Corner accents
    final cornerPaint = Paint()
      ..color = ThemeConstants.primaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    const cornerLen = 24.0;
    final corners = [
      [left, top, 1.0, 1.0],
      [left + scanAreaSize, top, -1.0, 1.0],
      [left, top + scanAreaSize, 1.0, -1.0],
      [left + scanAreaSize, top + scanAreaSize, -1.0, -1.0],
    ];
    for (final c in corners) {
      canvas.drawLine(Offset(c[0], c[1]), Offset(c[0] + cornerLen * c[2], c[1]), cornerPaint);
      canvas.drawLine(Offset(c[0], c[1]), Offset(c[0], c[1] + cornerLen * c[3]), cornerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
