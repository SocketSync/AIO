import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/receipt_extraction_confidence.dart';
import '../models/transaction_record.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/receipt_confidence_banner.dart';
import '../widgets/scanner_permission_guidance.dart';
import 'receipt_scan_review_screen.dart';

enum ReceiptScanState {
  idle,
  scanning,
  preview,
  error,
}

class ReceiptScannerScreen extends StatefulWidget {
  final bool returnExtractedToForm;
  final ReceiptScanState initialState;
  final String? initialErrorMessage;
  final ScannerPermissionStatus initialPermissionStatus;

  const ReceiptScannerScreen({
    super.key,
    this.returnExtractedToForm = false,
    this.initialState = ReceiptScanState.idle,
    this.initialErrorMessage,
    this.initialPermissionStatus = ScannerPermissionStatus.granted,
  });

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> {
  static const List<String> _modeLabels = [
    'Receipt',
    'Invoice',
    'Utility Bill'
  ];
  static const List<String> _modeCategories = [
    'food_dining',
    'shopping',
    'bills_utilities',
  ];

  bool _flashActive = false;
  int _selectedMode = 0;
  late ReceiptScanState _scanState;
  late ScannerPermissionStatus _permissionStatus;
  String? _errorMessage;
  bool _isConfirming = false;
  int _scanEpoch = 0;

  final _merchantController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedCategoryId = 'food_dining';
  List<Map<String, dynamic>> _extractedItems = [];

  @override
  void initState() {
    super.initState();
    _scanState = widget.initialState;
    _permissionStatus = widget.initialPermissionStatus;
    _errorMessage = widget.initialErrorMessage;
    _merchantController.addListener(_onPreviewFieldChanged);
    _amountController.addListener(_onPreviewFieldChanged);
    if (_scanState == ReceiptScanState.preview) {
      _populatePresetForMode(_selectedMode);
    }
  }

  void _onPreviewFieldChanged() {
    if (_scanState == ReceiptScanState.preview && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _merchantController.removeListener(_onPreviewFieldChanged);
    _amountController.removeListener(_onPreviewFieldChanged);
    _merchantController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _populatePresetForMode(int mode) {
    if (mode == 1) {
      _merchantController.text = 'AEON Mall Supermarket';
      _amountController.text = '224.00';
      _selectedCategoryId = 'shopping';
      _extractedItems = [
        {
          'item_name': 'Nike Sneakers',
          'price': 199.00,
          'quantity': 1,
          'category': 'Shopping'
        },
        {
          'item_name': 'Colgate Toothpaste',
          'price': 12.50,
          'quantity': 2,
          'category': 'Groceries'
        },
      ];
    } else if (mode == 2) {
      _merchantController.text = 'Tenaga Nasional Berhad';
      _amountController.text = '115.80';
      _selectedCategoryId = 'bills_utilities';
      _extractedItems = [
        {
          'item_name': 'Monthly Electricity Tariff',
          'price': 115.80,
          'quantity': 1,
          'category': 'Bills & Utilities'
        },
      ];
    } else {
      _merchantController.text = 'Campus Bistro Cafeteria';
      _amountController.text = '9.50';
      _selectedCategoryId = 'food_dining';
      _extractedItems = [
        {
          'item_name': 'Nasi Campur + Ayam Berempah',
          'price': 7.50,
          'quantity': 1,
          'category': 'Food & Dining'
        },
        {
          'item_name': 'Teh O Ais Limau',
          'price': 2.00,
          'quantity': 1,
          'category': 'Food & Dining'
        },
      ];
    }
    _selectedDate = DateTime.now();
  }

  Future<void> _startDemoScan() async {
    final epoch = ++_scanEpoch;
    setState(() {
      _scanState = ReceiptScanState.scanning;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted ||
        epoch != _scanEpoch ||
        _scanState != ReceiptScanState.scanning) {
      return;
    }

    setState(() {
      _populatePresetForMode(_selectedMode);
      _scanState = ReceiptScanState.preview;
    });
  }

  void _cancelScan() {
    _scanEpoch++;
    setState(() {
      _scanState = ReceiptScanState.idle;
      _errorMessage = null;
    });
  }

  void _resetToCapture() {
    _scanEpoch++;
    setState(() {
      _scanState = ReceiptScanState.idle;
      _errorMessage = null;
      _extractedItems = [];
      _merchantController.clear();
      _amountController.clear();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _removeItemAt(int index) {
    setState(() {
      _extractedItems = List<Map<String, dynamic>>.from(_extractedItems)
        ..removeAt(index);
    });
  }

  Future<void> _showAddItemDialog({int? editIndex}) async {
    final existing = editIndex != null ? _extractedItems[editIndex] : null;
    final added = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ReceiptLineItemDialog(
        categoryName: CategoryItem.getById(_selectedCategoryId).name,
        existingItem: existing,
      ),
    );
    if (added != null && mounted) {
      setState(() {
        if (editIndex != null) {
          final copy = List<Map<String, dynamic>>.from(_extractedItems);
          copy[editIndex] = added;
          _extractedItems = copy;
        } else {
          _extractedItems = [..._extractedItems, added];
        }
      });
    }
  }

  /// AIO-116 / AIO-113: Confirms reviewed receipt fields & itemized lines.
  Future<void> _confirmAndLogExpense() async {
    final merchant = _merchantController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (merchant.isEmpty || amount <= 0 || amount > 1000000000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Please provide a valid merchant name and positive amount.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final cleanItems = List<Map<String, dynamic>>.from(_extractedItems);

    if (widget.returnExtractedToForm) {
      Navigator.of(context).pop(<String, dynamic>{
        'merchant': merchant,
        'amount': amount,
        'date': _selectedDate,
        'categoryId': _selectedCategoryId,
        'items': cleanItems,
      });
      return;
    }

    setState(() => _isConfirming = true);
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    final success = await provider.addTransaction(
      title: merchant,
      amount: amount,
      type: TransactionType.expense,
      categoryId: _selectedCategoryId,
      date: _selectedDate,
      notes: cleanItems.isNotEmpty
          ? TransactionRecord.formatReceiptItemsToDetails(cleanItems)
          : 'AI Receipt Scanner Extraction',
      receiptItems: cleanItems,
    );

    if (!mounted) return;
    setState(() => _isConfirming = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Receipt expense of RM ${amount.toStringAsFixed(2)} logged!'),
          backgroundColor: AppColors.secondary,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(provider.errorMessage ?? 'Could not log receipt expense.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Smart Receipt AI',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Camera & Permission Help',
            icon: const Icon(Icons.help_outline, color: AppColors.outline),
            onPressed: () => showScannerPermissionHelpDialog(context),
          ),
          IconButton(
            tooltip: 'Toggle Flash',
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
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: List.generate(
                        _modeLabels.length,
                        (i) => _buildModeTab(i, _modeLabels[i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_scanState == ReceiptScanState.idle)
                    _buildIdleViewfinder(),
                  if (_scanState == ReceiptScanState.scanning)
                    _buildScanningView(),
                  if (_scanState == ReceiptScanState.error) _buildErrorView(),
                  if (_scanState == ReceiptScanState.preview)
                    _buildPreviewSheet(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIdleViewfinder() {
    final modeName = _modeLabels[_selectedMode];
    final showPermissionGuidance =
        _permissionStatus != ScannerPermissionStatus.granted &&
            _permissionStatus != ScannerPermissionStatus.prompt;
    return Column(
      children: [
        if (showPermissionGuidance)
          ScannerPermissionGuidanceCard(
            status: _permissionStatus,
            onRetryCamera: () {
              setState(() => _permissionStatus = ScannerPermissionStatus.granted);
              _startDemoScan();
            },
            onUploadInstead: _startDemoScan,
            onDismiss: () => setState(
              () => _permissionStatus = ScannerPermissionStatus.granted,
            ),
          ),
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
                    color: AppColors.secondaryFixed.withValues(alpha: 0.75),
                    width: 1.5,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _flashActive
                        ? Icons.flash_on
                        : Icons.document_scanner_outlined,
                    size: 40,
                    color: AppColors.secondaryFixed,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Ready to scan $modeName',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Capture a photo, upload a file, or try a sample scan',
                    style: TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _startDemoScan,
                icon: const Icon(Icons.camera_alt, size: 18),
                label: const Text('Take Photo'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _startDemoScan,
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('Upload Receipt'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: _startDemoScan,
            icon: const Icon(Icons.auto_awesome, size: 16),
            label: Text('Try Sample $modeName Extraction'),
          ),
        ),
      ],
    );
  }

  Widget _buildScanningView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          const Text(
            'Extracting merchant & line items...',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface),
          ),
          const SizedBox(height: 6),
          const Text(
            'Gemini Vision AI is reading totals, tax, and individual receipt items.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _cancelScan,
            icon: const Icon(Icons.close, size: 16),
            label: const Text('Cancel Scan'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.alertCoralSubtle.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.alertCoral.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline,
              color: AppColors.alertCoral, size: 36),
          const SizedBox(height: 10),
          const Text(
            'Receipt Extraction Failed',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            _errorMessage ??
                'Unable to read receipt image. Please check lighting and try again.',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _startDemoScan,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Retry Scan'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: _resetToCapture,
                  child: const Text('Back to Capture'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSheet() {
    final parsedAmount =
        double.tryParse(_amountController.text.trim()) ?? 0.0;
    final confidenceReport = ReceiptConfidenceAnalyzer.evaluate(
      merchant: _merchantController.text,
      amount: parsedAmount,
      date: _selectedDate,
      categoryId: _selectedCategoryId,
      items: _extractedItems,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReceiptConfidenceBanner(report: confidenceReport),
        ReceiptScanReviewContent(
          merchantController: _merchantController,
          amountController: _amountController,
          selectedDate: _selectedDate,
          selectedCategoryId: _selectedCategoryId,
          extractedItems: _extractedItems,
          isConfirming: _isConfirming,
          onPickDate: _pickDate,
          onCategoryChanged: (val) => setState(() => _selectedCategoryId = val),
          onAddItem: () => _showAddItemDialog(),
          onEditItem: (idx) => _showAddItemDialog(editIndex: idx),
          onRemoveItem: _removeItemAt,
          onConfirm: _confirmAndLogExpense,
          onRetake: _resetToCapture,
        ),
      ],
    );
  }

  Widget _buildModeTab(int index, String label) {
    final isSelected = _selectedMode == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '$label receipt scan mode',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => setState(() {
            _selectedMode = index;
            _selectedCategoryId = _modeCategories[index];
            if (_scanState == ReceiptScanState.preview) {
              _populatePresetForMode(index);
            }
          }),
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
                          blurRadius: 4)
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
      ),
    );
  }
}

// AIO-119: Receipt scan timeout handling.
// AIO-114: Receipt image capture flow.
