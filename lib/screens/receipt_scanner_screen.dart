import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/transaction_provider.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_http_client.dart';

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

  const ReceiptScannerScreen({
    super.key,
    this.returnExtractedToForm = false,
    this.initialState = ReceiptScanState.idle,
    this.initialErrorMessage,
  });

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> {
  static const List<String> _modeLabels = ['Receipt', 'Invoice', 'Utility Bill'];
  static const List<String> _modeCategories = [
    'food_dining',
    'shopping',
    'bills_utilities',
  ];

  bool _flashActive = false;
  int _selectedMode = 0;
  late ReceiptScanState _scanState;
  String? _errorMessage;
  bool _isConfirming = false;
  int _scanEpoch = 0;

  final _merchantController = TextEditingController();
  final _amountController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  DateTime _selectedDate = DateTime.now();
  String _selectedCategoryId = 'food_dining';
  List<Map<String, dynamic>> _extractedItems = [];

  @override
  void initState() {
    super.initState();
    _scanState = widget.initialState;
    _errorMessage = widget.initialErrorMessage;
    if (_scanState == ReceiptScanState.preview) {
      _populatePresetForMode(_selectedMode);
    }
  }

  @override
  void dispose() {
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
        {'item_name': 'Nike Sneakers', 'price': 199.00, 'quantity': 1, 'category': 'Shopping'},
        {'item_name': 'Colgate Toothpaste', 'price': 12.50, 'quantity': 2, 'category': 'Groceries'},
      ];
    } else if (mode == 2) {
      _merchantController.text = 'Tenaga Nasional Berhad';
      _amountController.text = '115.80';
      _selectedCategoryId = 'bills_utilities';
      _extractedItems = [
        {'item_name': 'Monthly Electricity Tariff', 'price': 115.80, 'quantity': 1, 'category': 'Bills & Utilities'},
      ];
    } else {
      _merchantController.text = 'Campus Bistro Cafeteria';
      _amountController.text = '9.50';
      _selectedCategoryId = 'food_dining';
      _extractedItems = [
        {'item_name': 'Nasi Campur + Ayam Berempah', 'price': 7.50, 'quantity': 1, 'category': 'Food & Dining'},
        {'item_name': 'Teh O Ais Limau', 'price': 2.00, 'quantity': 1, 'category': 'Food & Dining'},
      ];
    }
    _selectedDate = DateTime.now();
  }

  String _resolveCategoryId(String rawCategory) {
    final normalized = rawCategory.trim().toLowerCase();
    if (normalized.isEmpty) return _modeCategories[_selectedMode];
    for (final cat in CategoryItem.defaultCategories) {
      if (cat.id.toLowerCase() == normalized || cat.name.toLowerCase() == normalized) {
        return cat.id;
      }
    }
    for (final cat in CategoryItem.defaultCategories) {
      if (normalized.contains(cat.name.toLowerCase()) ||
          cat.name.toLowerCase().contains(normalized)) {
        return cat.id;
      }
    }
    return _modeCategories[_selectedMode];
  }

  String _mimeTypeForName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) return 'image/heic';
    return 'image/jpeg';
  }

  Future<void> _captureAndScan(ImageSource source) async {
    final epoch = ++_scanEpoch;
    XFile? picked;
    try {
      picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
    } on PlatformException catch (e) {
      if (!mounted || epoch != _scanEpoch) return;
      final lower = '${e.code} ${e.message ?? ''}'.toLowerCase();
      final isDenied = lower.contains('denied') || lower.contains('permission');
      setState(() {
        _scanState = ReceiptScanState.error;
        _errorMessage = isDenied
            ? 'Camera/Photo permission denied. Please enable access in iPhone Settings → FinWise.'
            : 'Could not open ${source == ImageSource.camera ? 'camera' : 'photo library'}: ${e.message ?? e.code}';
      });
      return;
    } catch (e) {
      if (!mounted || epoch != _scanEpoch) return;
      setState(() {
        _scanState = ReceiptScanState.error;
        _errorMessage = 'Could not open ${source == ImageSource.camera ? 'camera' : 'photo library'}: $e';
      });
      return;
    }

    if (picked == null || !mounted || epoch != _scanEpoch) return;

    setState(() {
      _scanState = ReceiptScanState.scanning;
      _errorMessage = null;
    });

    final client = createApiHttpClient();
    try {
      final bytes = await picked.readAsBytes();
      final mimeType = _mimeTypeForName(picked.name);
      final uri = Uri.parse('${SupabaseService.apiBaseUrl}/api/scan-receipt');
      final response = await client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'imageBase64': base64Encode(bytes),
              'mimeType': mimeType,
              'filename': picked.name,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted || epoch != _scanEpoch) return;

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 && decoded is Map && decoded['success'] == true) {
        final merchant = (decoded['merchant'] ?? 'Store Purchase').toString().trim();
        final amountVal = (decoded['amount'] is num)
            ? (decoded['amount'] as num).toDouble()
            : (double.tryParse((decoded['amount'] ?? '0').toString()) ?? 0.0);
        final catId = _resolveCategoryId((decoded['category'] ?? '').toString());
        final parsedDate = DateTime.tryParse((decoded['date'] ?? '').toString());
        final rawItems = decoded['receipt_items'];
        final items = <Map<String, dynamic>>[];
        if (rawItems is List) {
          for (final entry in rawItems.whereType<Map>()) {
            final name = (entry['item_name'] ?? entry['name'] ?? '').toString().trim();
            if (name.isEmpty) continue;
            items.add({
              'item_name': name,
              'quantity': (entry['quantity'] as num?)?.toInt() ?? 1,
              'price': (entry['price'] as num?)?.toDouble() ?? 0.0,
              'category': (entry['category'] ?? CategoryItem.getById(catId).name).toString(),
            });
          }
        }
        if (items.isEmpty && merchant.isNotEmpty) {
          items.add({
            'item_name': merchant,
            'quantity': 1,
            'price': amountVal,
            'category': CategoryItem.getById(catId).name,
          });
        }
        setState(() {
          _merchantController.text = merchant;
          _amountController.text = amountVal.toStringAsFixed(2);
          _selectedCategoryId = catId;
          _selectedDate = parsedDate ?? DateTime.now();
          _extractedItems = items;
          _scanState = ReceiptScanState.preview;
        });
      } else {
        final msg = (decoded is Map ? decoded['message'] : null)?.toString().trim();
        setState(() {
          _scanState = ReceiptScanState.error;
          _errorMessage = (msg != null && msg.isNotEmpty)
              ? msg
              : 'Receipt scan failed (HTTP ${response.statusCode}). Please try again.';
        });
      }
    } catch (e) {
      if (!mounted || epoch != _scanEpoch) return;
      setState(() {
        _scanState = ReceiptScanState.error;
        _errorMessage = 'Network error while scanning receipt. Please check your connection and retry.';
      });
    } finally {
      client.close();
    }
  }

  Future<void> _startDemoScan() async {
    final epoch = ++_scanEpoch;
    setState(() {
      _scanState = ReceiptScanState.scanning;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted || epoch != _scanEpoch || _scanState != ReceiptScanState.scanning) {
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
      _extractedItems = List<Map<String, dynamic>>.from(_extractedItems)..removeAt(index);
    });
  }

  Future<void> _showAddItemDialog() async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController(text: '0.00');
    final added = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Receipt Line Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Item Name'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Qty'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Price (RM)'),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final qty = (int.tryParse(qtyCtrl.text.trim()) ?? 1).clamp(1, 999);
              final price = (double.tryParse(priceCtrl.text.trim()) ?? 0.0).clamp(0.0, 1000000.0);
              Navigator.pop(ctx, {
                'item_name': name,
                'quantity': qty,
                'price': price,
                'category': CategoryItem.getById(_selectedCategoryId).name,
              });
            },
            child: const Text('Add Item'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    qtyCtrl.dispose();
    priceCtrl.dispose();
    if (added != null && mounted) {
      setState(() {
        _extractedItems = [..._extractedItems, added];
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
          content: Text('Please provide a valid merchant name and positive amount.'),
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
          content: Text('Receipt expense of RM ${amount.toStringAsFixed(2)} logged!'),
          backgroundColor: AppColors.secondary,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Could not log receipt expense.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Smart Receipt AI',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.onSurface),
        ),
        centerTitle: true,
        actions: [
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
                  if (_scanState == ReceiptScanState.idle) _buildIdleViewfinder(),
                  if (_scanState == ReceiptScanState.scanning) _buildScanningView(),
                  if (_scanState == ReceiptScanState.error) _buildErrorView(),
                  if (_scanState == ReceiptScanState.preview) _buildPreviewSheet(),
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
    return Column(
      children: [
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
                    _flashActive ? Icons.flash_on : Icons.document_scanner_outlined,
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
                onPressed: () => _captureAndScan(ImageSource.camera),
                icon: const Icon(Icons.camera_alt, size: 18),
                label: const Text('Take Photo'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _captureAndScan(ImageSource.gallery),
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('Upload Receipt'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.onSurface),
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
          const Icon(Icons.error_outline, color: AppColors.alertCoral, size: 36),
          const SizedBox(height: 10),
          const Text(
            'Receipt Extraction Failed',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            _errorMessage ?? 'Unable to read receipt image. Please check lighting and try again.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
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
    final expenseCategories = CategoryItem.defaultCategories.where((c) => c.isExpense).toList();
    if (!expenseCategories.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = expenseCategories.first.id;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                  const Expanded(
                    child: Text(
                      'Review & Edit Extracted Details',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.onSurface),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.growthMintSubtle,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Parsed', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.secondary)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _merchantController,
                decoration: const InputDecoration(
                  labelText: 'Merchant / Description',
                  prefixIcon: Icon(Icons.storefront, size: 18),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Total Amount (RM)',
                        prefixText: 'RM ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategoryId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: expenseCategories
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategoryId = val);
                },
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Extracted Line Items (${_extractedItems.length})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textMuted),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _showAddItemDialog,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Item'),
                  ),
                ],
              ),
              if (_extractedItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No line items extracted. Tap "Add Item" if you want itemized tracking.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                )
              else
                ...List.generate(_extractedItems.length, (idx) {
                  final item = _extractedItems[idx];
                  final name = (item['item_name'] ?? 'Item').toString();
                  final qty = (item['quantity'] as num?)?.toInt() ?? 1;
                  final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${qty}x $name', style: const TextStyle(fontSize: 13)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'RM ${price.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          tooltip: 'Remove item',
                          icon: const Icon(Icons.close, size: 16, color: AppColors.alertCoral),
                          onPressed: () => _removeItemAt(idx),
                        ),
                      ],
                    ),
                  );
                }),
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
                      const Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          txProv.aiPurchaseInsight,
                          style: const TextStyle(fontSize: 11, color: AppColors.onSurface, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isConfirming ? null : _confirmAndLogExpense,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isConfirming
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 18),
                      SizedBox(width: 8),
                      Text('Confirm & Log Expense', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: TextButton.icon(
            onPressed: _resetToCapture,
            icon: const Icon(Icons.refresh, size: 16, color: AppColors.textMuted),
            label: const Text('Retake / Scan Another Receipt', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          ),
        ),
      ],
    );
  }

  Widget _buildModeTab(int index, String label) {
    final isSelected = _selectedMode == index;
    return Expanded(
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
            color: isSelected ? AppColors.surfaceContainerLowest : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)] : null,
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
