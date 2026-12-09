import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Cancellation token allowing in-flight receipt uploads to be aborted cleanly.
class ReceiptScanCancelToken {
  bool _isCancelled = false;
  void Function()? _onCancel;

  bool get isCancelled => _isCancelled;

  void attach(void Function() onCancel) {
    if (_isCancelled) {
      onCancel();
      return;
    }
    _onCancel = onCancel;
  }

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    final callback = _onCancel;
    _onCancel = null;
    callback?.call();
  }
}

/// Structured outcome of a server-side or local receipt scan upload.
class ReceiptScanResponse {
  final bool success;
  final String merchant;
  final double amount;
  final String? date;
  final String category;
  final List<Map<String, dynamic>> items;
  final bool cancelled;
  final bool timedOut;
  final String? errorMessage;

  const ReceiptScanResponse({
    required this.success,
    this.merchant = '',
    this.amount = 0.0,
    this.date,
    this.category = 'Other Expenses',
    this.items = const [],
    this.cancelled = false,
    this.timedOut = false,
    this.errorMessage,
  });

  factory ReceiptScanResponse.failure(
    String message, {
    bool cancelled = false,
    bool timedOut = false,
  }) {
    return ReceiptScanResponse(
      success: false,
      cancelled: cancelled,
      timedOut: timedOut,
      errorMessage: message,
    );
  }
}

/// Handles MIME validation, payload size checks, timeouts, and cancellation
/// for receipt camera captures and file/gallery uploads.
class ReceiptScannerService {
  static const int maxRawBytes = 7500000;
  static const Duration defaultTimeout = Duration(seconds: 20);
  static const Set<String> allowedMimeTypes = {
    'image/jpeg',
    'image/jpg',
    'image/png',
    'image/webp',
    'image/heic',
    'image/heif',
    'application/pdf',
  };

  final Uri endpointUri;
  final http.Client Function() _clientFactory;
  final Duration timeout;

  ReceiptScannerService({
    Uri? endpointUri,
    http.Client Function()? clientFactory,
    this.timeout = defaultTimeout,
  })  : endpointUri = endpointUri ??
            Uri.parse('https://finwise-app.xyz/api/scan-receipt'),
        _clientFactory = clientFactory ?? http.Client.new;

  /// Resolves MIME type from an explicit type or falls back to the filename extension.
  static String? resolveMimeType({
    String? mimeType,
    required String filename,
  }) {
    final normalizedMime = (mimeType ?? '').trim().toLowerCase();
    if (normalizedMime.isNotEmpty) {
      if (normalizedMime == 'image/jpg') return 'image/jpeg';
      if (allowedMimeTypes.contains(normalizedMime)) return normalizedMime;
      return null;
    }

    final lowerName = filename.trim().toLowerCase();
    if (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg')) {
      return 'image/jpeg';
    }
    if (lowerName.endsWith('.png')) return 'image/png';
    if (lowerName.endsWith('.webp')) return 'image/webp';
    if (lowerName.endsWith('.heic') || lowerName.endsWith('.heif')) {
      return 'image/heic';
    }
    if (lowerName.endsWith('.pdf')) return 'application/pdf';
    return null;
  }

  /// Validates and uploads receipt bytes with timeout & cancel support.
  Future<ReceiptScanResponse> scanReceiptBytes({
    required Uint8List bytes,
    required String filename,
    String? mimeType,
    String transactionType = 'expense',
    List<String> categories = const [],
    List<String> accounts = const [],
    ReceiptScanCancelToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled == true) {
      return ReceiptScanResponse.failure(
        'Receipt scan cancelled.',
        cancelled: true,
      );
    }

    if (bytes.isEmpty) {
      return ReceiptScanResponse.failure('Selected file is empty.');
    }

    if (bytes.length > maxRawBytes) {
      return ReceiptScanResponse.failure(
        'Receipt file exceeds the 7.5 MB upload limit. Please compress or retake the photo.',
      );
    }

    final resolvedMime = resolveMimeType(mimeType: mimeType, filename: filename);
    if (resolvedMime == null) {
      return ReceiptScanResponse.failure(
        'Unsupported receipt file type. Please use JPG, PNG, WebP, HEIC, or PDF.',
      );
    }

    final client = _clientFactory();
    var clientClosed = false;
    Timer? timeoutTimer;
    final requestCompleter = Completer<http.Response>();

    void closeClient() {
      if (!clientClosed) {
        clientClosed = true;
        client.close();
      }
    }

    cancelToken?.attach(() {
      timeoutTimer?.cancel();
      closeClient();
      if (!requestCompleter.isCompleted) {
        requestCompleter.completeError(StateError('cancelled'));
      }
    });

    try {
      final dataUrl = 'data:$resolvedMime;base64,${base64Encode(bytes)}';
      final payload = jsonEncode({
        'filename': filename,
        'mimeType': resolvedMime,
        'imageBase64': dataUrl,
        'transactionType': transactionType,
        'categories': categories,
        'accounts': accounts,
      });

      timeoutTimer = Timer(timeout, () {
        if (!requestCompleter.isCompleted) {
          requestCompleter.completeError(TimeoutException('Receipt scan timed out'));
        }
        closeClient();
      });

      client
          .post(
            endpointUri,
            headers: const {'Content-Type': 'application/json'},
            body: payload,
          )
          .then((res) {
        if (!requestCompleter.isCompleted) {
          requestCompleter.complete(res);
        }
      }).catchError((Object err, StackTrace st) {
        if (!requestCompleter.isCompleted) {
          requestCompleter.completeError(err, st);
        }
      });

      final response = await requestCompleter.future;

      if (cancelToken?.isCancelled == true) {
        return ReceiptScanResponse.failure(
          'Receipt scan cancelled.',
          cancelled: true,
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        String message = 'Receipt scan failed (HTTP ${response.statusCode}).';
        try {
          final decodedErr = jsonDecode(response.body);
          if (decodedErr is Map && decodedErr['message'] is String) {
            message = decodedErr['message'] as String;
          }
        } catch (_) {}
        return ReceiptScanResponse.failure(message);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return ReceiptScanResponse.failure('Invalid response format from scanner API.');
      }

      if (decoded['invalidApiKey'] == true ||
          decoded['rateLimited'] == true ||
          decoded['allModelsFailed'] == true) {
        return ReceiptScanResponse.failure(
          (decoded['message'] as String?) ?? 'AI scanner temporarily unavailable.',
        );
      }

      final rawItems = decoded['receipt_items'] ?? decoded['items'] ?? const [];
      final normalizedItems = <Map<String, dynamic>>[];
      if (rawItems is List) {
        for (final entry in rawItems) {
          if (entry is Map) {
            final name = (entry['item_name'] ?? entry['name'] ?? '').toString().trim();
            if (name.isEmpty) continue;
            final priceNum = double.tryParse('${entry['price'] ?? 0}') ?? 0.0;
            final qtyNum = int.tryParse('${entry['quantity'] ?? 1}') ?? 1;
            normalizedItems.add({
              'item_name': name,
              'price': priceNum < 0 ? 0.0 : priceNum,
              'quantity': qtyNum < 1 ? 1 : qtyNum,
              'category': (entry['category'] ?? decoded['category'] ?? 'Other Expenses').toString(),
            });
          } else if (entry is String && entry.trim().isNotEmpty) {
            normalizedItems.add({
              'item_name': entry.trim(),
              'price': 0.0,
              'quantity': 1,
              'category': (decoded['category'] ?? 'Other Expenses').toString(),
            });
          }
        }
      }

      final amountVal = double.tryParse('${decoded['amount'] ?? 0}') ?? 0.0;
      return ReceiptScanResponse(
        success: true,
        merchant: (decoded['merchant'] ?? '').toString().trim(),
        amount: amountVal < 0 ? 0.0 : amountVal,
        date: decoded['date']?.toString(),
        category: (decoded['category'] ?? 'Other Expenses').toString().trim(),
        items: normalizedItems,
      );
    } on TimeoutException {
      return ReceiptScanResponse.failure(
        'Receipt scan timed out after ${timeout.inSeconds} seconds. Please retry.',
        timedOut: true,
      );
    } catch (err) {
      if (cancelToken?.isCancelled == true) {
        return ReceiptScanResponse.failure(
          'Receipt scan cancelled.',
          cancelled: true,
        );
      }
      return ReceiptScanResponse.failure(
        'Could not upload receipt for scanning. Please check your connection and retry.',
      );
    } finally {
      timeoutTimer?.cancel();
      closeClient();
    }
  }
}
