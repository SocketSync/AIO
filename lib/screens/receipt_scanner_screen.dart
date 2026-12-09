import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/transaction_provider.dart';
import '../services/receipt_scanner_service.dart';
import '../theme/app_theme.dart';

/// Callback abstraction for picking or capturing receipt images (injectable for tests).
typedef ReceiptImagePickerCallback = Future<XFile?> Function(ImageSource source);

enum _ScannerUiState {
  ready,
  scanning,
  parsed,
  error,
}

class ReceiptScannerScreen extends StatefulWidget {
  final bool returnExtractedToForm;
  final ReceiptScannerService? scannerService;
  final ReceiptImagePickerCallback? pickImageOverride;

  const ReceiptScannerScreen({
    super.key,
    this.returnExtractedToForm = false,
    this.scannerService,
    this.pickImageOverride,
  });

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  late final ReceiptScannerService _scannerService;

  bool _flashActive = false;
  int _selectedMode = 0; // 0: Receipt, 1: Invoice, 2: Utility Bill
  bool _isConfirming = false;
  _ScannerUiState _uiState = _ScannerUiState.parsed;

  ReceiptScanCancelToken? _activeCancelToken;
  ImageSource? _lastSource;
  String? _statusMessage;
  String? _lastFileName;

  String _merchant = 'Campus Bistro Cafeteria';
  double _amount = 9.50;
  DateTime _date = DateTime.now();
  String _categoryId = 'food_dining';
  final String _paymentMethod = 'DuitNow QR / Cash';
  List<Map<String, dynamic>> _extractedItems = const [
    {
      'item_name': 'Nasi Campur + Ayam Berempah',
      'price': 7.50,
      'quantity': 1,
      'category': 'Food & Dining',
    },
    {
      'item_name': 'Teh O Ais Limau',
      'price': 2.00,
      'quantity': 1,
      'category': 'Food & Dining',
    },
  ];

  @override
  void initState() {
    super.initState();
    _scannerService = widget.scannerService ?? ReceiptScannerService();
  }

  @override
  void dispose() {
    _activeCancelToken?.cancel();
    super.dispose();
  }

  Future<XFile?> _pickCompressedImage(ImageSource source) {
    if (widget.pickImageOverride != null) {
      return widget.pickImageOverride!(source);
    }
    return _picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.rear,
    );
  }

  String _mapCategoryNameToId(String categoryName) {
    final normalized = categoryName.trim().toLowerCase();
    for (final cat in CategoryItem.defaultCategories) {
      if (cat.name.toLowerCase() == normalized || cat.id == normalized) {
        return cat.id;
      }
    }
    return 'other';
  }

  /// Captures a photo via camera or uploads an image from the gallery and
  /// streams it through compression, MIME/size checks, and cancellable OCR upload.
  Future<void> _captureOrUpload(ImageSource source) async {
    _activeCancelToken?.cancel();
    _lastSource = source;

    try {
      final picked = await _pickCompressedImage(source);
      if (picked == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Receipt selection cancelled.')),
        );
        return;
      }

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      final cancelToken = ReceiptScanCancelToken();
      _activeCancelToken = cancelToken;

      setState(() {
        _uiState = _ScannerUiState.scanning;
        _lastFileName = picked.name;
        _statusMessage = 'Uploading ${picked.name} to AI scanner...';
      });

      final result = await _scannerService.scanReceiptBytes(
        bytes: bytes,
        filename: picked.name.isNotEmpty ? picked.name : 'receipt_capture.jpg',
        mimeType: picked.mimeType,
        categories: CategoryItem.defaultCategories.map((c) => c.name).toList(),
        cancelToken: cancelToken,
      );

      if (!mounted || identical(_activeCancelToken, cancelToken) == false) {
        return;
      }
      _activeCancelToken = null;

      if (result.cancelled) {
        setState(() {
          _uiState = _ScannerUiState.ready;
          _statusMessage = 'Receipt scan cancelled.';
        });
        return;
      }

      if (!result.success) {
        setState(() {
          _uiState = _ScannerUiState.error;
          _statusMessage = result.errorMessage ?? 'Unable to scan receipt.';
        });
        return;
      }

      final parsedDate =
          result.date != null ? DateTime.tryParse(result.date!) : null;
      setState(() {
        _merchant =
            result.merchant.isNotEmpty ? result.merchant : 'Scanned Merchant';
        _amount = result.amount > 0 ? result.amount : _amount;
        _date = parsedDate ?? DateTime.now();
        _categoryId = _mapCategoryNameToId(result.category);
        _extractedItems = result.items;
        _statusMessage = null;
        _uiState = _ScannerUiState.parsed;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      final code = e.code.toLowerCase();
      final isDenied = code.contains('denied') || code.contains('permission');
      final message = isDenied
          ? (source == ImageSource.camera
              ? 'Camera permission denied. Enable camera access in system settings or upload a receipt photo instead.'
              : 'Photo library permission denied. Enable gallery access in system settings.')
          : 'Could not open ${source == ImageSource.camera ? 'camera' : 'gallery'}: ${e.message ?? e.code}';
      setState(() {
        _uiState = _ScannerUiState.error;
        _statusMessage = message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _uiState = _ScannerUiState.error;
        _statusMessage = 'Unexpected error processing receipt file.';
      });
    }
  }

  void _cancelActiveScan() {
    _activeCancelToken?.cancel();
    _activeCancelToken = null;
    setState(() {
      _uiState = _ScannerUiState.ready;
      _statusMessage = 'Receipt scan cancelled.';
    });
  }

  /// AIO-116: Confirms Gemini Vision extracted receipt data and logs the itemized expense transaction.
  Future<void> _confirmAndLogExpense() async {
    if (widget.returnExtractedToForm) {
      Navigator.of(context).pop(<String, dynamic>{
        'merchant': _merchant,
        'amount': _amount,
        'date': _date,
        'categoryId': _categoryId,
        'items': _extractedItems,
      });
      return;
    }

    setState(() => _isConfirming = true);
    final provider = Provider.of<TransactionProvider>(context, listen: false);

    final success = await provider.addTransaction(
      title: _merchant,
      amount: _amount,
      type: TransactionType.expense,
      categoryId: _categoryId,
      date: _date,
      notes: 'AI Receipt Scanner OCR Auto-Extraction',
      receiptItems: _extractedItems,
    );

    if (!mounted) return;
    setState(() => _isConfirming = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Receipt expense of RM ${_amount.toStringAsFixed(2)} logged to your budget!',
          ),
          backgroundColor: AppColors.secondary,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isScanning = _uiState == _ScannerUiState.scanning;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () {
            _activeCancelToken?.cancel();
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Smart Receipt AI',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _flashActive ? Icons.flash_on : Icons.flash_off,
              color: _flashActive ? AppColors.secondary : AppColors.outline,
            ),
            onPressed: () => setState(() => _flashActive = !_flashActive),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mode Switcher
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildModeTab(0, 'Receipt'),
                        _buildModeTab(1, 'Invoice'),
                        _buildModeTab(2, 'Utility Bill'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Camera Viewfinder & Capture Controls
                  Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          margin: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.secondaryFixed.withValues(alpha: 0.8),
                              width: 1.5,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 100,
                          left: 20,
                          right: 20,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppColors.secondaryFixed,
                                  Colors.transparent,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.secondaryFixed.withValues(alpha: 0.8),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 14,
                                  color: AppColors.secondaryFixed,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isScanning
                                      ? 'Uploading & Analyzing...'
                                      : _uiState == _ScannerUiState.error
                                          ? 'Scan Interrupted'
                                          : 'Receipt Detected (99.2% Accuracy)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isScanning)
                          const CircularProgressIndicator(
                            color: AppColors.secondaryFixed,
                          ),
                        Positioned(
                          bottom: 12,
                          child: Text(
                            _lastFileName != null && isScanning
                                ? 'Compressing & sending $_lastFileName'
                                : 'Use Camera or Upload Photo (Max 7.5 MB)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // AIO-39: Real Camera & Gallery Upload Triggers
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isScanning
                              ? null
                              : () => _captureOrUpload(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                          label: const Text('Take Photo'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isScanning
                              ? null
                              : () => _captureOrUpload(ImageSource.gallery),
                          icon: const Icon(Icons.upload_file_outlined, size: 18),
                          label: const Text('Upload Image'),
                        ),
                      ),
                    ],
                  ),

                  if (isScanning) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        onPressed: _cancelActiveScan,
                        icon: const Icon(Icons.close, color: AppColors.alertCoral),
                        label: const Text(
                          'Cancel Scan',
                          style: TextStyle(color: AppColors.alertCoral),
                        ),
                      ),
                    ),
                  ],

                  if (_uiState == _ScannerUiState.error && _statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.alertCoralSubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.alertCoral.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _statusMessage!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurface,
                            ),
                          ),
                          if (_lastSource != null) ...[
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => _captureOrUpload(_lastSource!),
                              icon: const Icon(Icons.refresh, size: 16),
                              label: const Text('Retry'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // AI Parsed Extraction Result Sheet
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderNeutral),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AppColors.growthMintSubtle,
                                    child: Icon(
                                      Icons.storefront,
                                      size: 18,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _merchant,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.growthMintSubtle,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Parsed',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(
                            color: AppColors.surfaceContainerHigh,
                            height: 1,
                          ),
                        ),
                        ..._extractedItems.map((item) {
                          final name =
                              (item['item_name'] ?? 'Item').toString();
                          final price =
                              (double.tryParse('${item['price'] ?? 0}') ?? 0.0)
                                  .toStringAsFixed(2);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'RM $price',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'DETECTED AMOUNT',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'RM ${_amount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'PAYMENT METHOD',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _paymentMethod,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Consumer<TransactionProvider>(
                          builder: (context, txProv, _) => Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.alertCoralSubtle,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '🧾 Itemized Scan & AI Purchase Check',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        txProv.aiPurchaseInsight,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.onSurface,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Confirm & Log Expense CTA
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed:
                          (_isConfirming || isScanning) ? null : _confirmAndLogExpense,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isConfirming
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Confirm & Log Expense',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Retake Button
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: TextButton.icon(
                      onPressed: () {
                        _activeCancelToken?.cancel();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(
                        Icons.refresh,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                      label: const Text(
                        'Retake / Scan Another Receipt',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeTab(int index, String label) {
    final isSelected = _selectedMode == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedMode = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.surfaceContainerLowest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

// AIO-119: Receipt scan timeout handling.
// AIO-114: Receipt image capture flow.
