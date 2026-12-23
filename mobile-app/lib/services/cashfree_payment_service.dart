import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:deenverse/util/app_constants.dart';
import 'package:deenverse/util/shard_prefrences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

/// Backend contract used by every Cashfree checkout in the app.
///
/// The Flutter client never creates a Cashfree order, never calls
/// `/pg/orders`, and never marks a payment as paid from the SDK callback alone.
/// Vendor split is attached only when the backend creates the order.
///
/// Create order — `POST /api/cashfree/create-order`
/// ```json
/// {
///   "purpose": "category_donation | mosque_donation | trust_membership | plan_purchase",
///   "amount": 10.0,
///   "currency": "INR",
///   "customer_id": "1",
///   "customer_name": "Name",
///   "customer_email": "user@example.com",
///   "customer_phone": "9999999999",
///   "payment_mode": "sandbox",
///   "payment_method_id": 1,
///   "category_id": 1,
///   "trust_id": 1,
///   "mosque_id": 1,
///   "sub_plan_id": 1,
///   "remarks": "",
///   "description": "",
///   "idempotency_key": "stable-for-retries-of-the-same-attempt"
/// }
/// ```
/// Response (flat or under `data`):
/// ```json
/// {
///   "status": true,
///   "order_id": "order_123",
///   "payment_session_id": "session_abc",
///   "environment": "sandbox"
/// }
/// ```
///
/// Verify — `POST /api/cashfree/verify-payment`
/// ```json
/// { "order_id": "order_123", "purpose": "mosque_donation" }
/// ```
/// Response:
/// ```json
/// {
///   "status": true,
///   "order_status": "PAID",
///   "transaction_id": "txn_1",
///   "cf_payment_id": "cf_1"
/// }
/// ```
/// Only `order_status` of `PAID` or `SUCCESS` is treated as paid.
class CashfreePurpose {
  static const categoryDonation = 'category_donation';
  static const mosqueDonation = 'mosque_donation';
  static const trustMembership = 'trust_membership';
  static const planPurchase = 'plan_purchase';
}

enum CashfreeEnvironment { sandbox, production }

enum CashfreePayStatus { paid, pending, failed }

class CashfreeSession {
  final String orderId;
  final String paymentSessionId;
  final CashfreeEnvironment environment;

  const CashfreeSession({
    required this.orderId,
    required this.paymentSessionId,
    required this.environment,
  });
}

class CashfreeSdkOutcome {
  final bool completedBySdk;
  final String? message;

  const CashfreeSdkOutcome.success()
      : completedBySdk = true,
        message = null;

  const CashfreeSdkOutcome.error(this.message) : completedBySdk = false;
}

typedef CashfreeCheckoutRunner = Future<CashfreeSdkOutcome> Function(
  CashfreeSession session,
);

class CashfreeCreateOrderRequest {
  final String purpose;
  final double amount;
  final String currency;
  final String customerId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String? paymentMode;
  final int? paymentMethodId;
  final int? categoryId;
  final int? trustId;
  final int? mosqueId;
  final int? subPlanId;
  final String? remarks;
  final String? description;
  final String? otherCategory;
  final String? clientId;
  final String? clientSecret;

  const CashfreeCreateOrderRequest({
    required this.purpose,
    required this.amount,
    this.currency = 'INR',
    this.customerId = '',
    this.customerName = '',
    this.customerEmail = '',
    this.customerPhone = '',
    this.paymentMode,
    this.paymentMethodId,
    this.categoryId,
    this.trustId,
    this.mosqueId,
    this.subPlanId,
    this.remarks,
    this.description,
    this.otherCategory,
    this.clientId,
    this.clientSecret,
  });

  CashfreeCreateOrderRequest filledFrom(CashfreeCustomer stored) {
    return CashfreeCreateOrderRequest(
      purpose: purpose,
      amount: amount,
      currency: currency,
      customerId: customerId.trim().isNotEmpty ? customerId : stored.id,
      customerName: customerName.trim().isNotEmpty ? customerName : stored.name,
      customerEmail:
          customerEmail.trim().isNotEmpty ? customerEmail : stored.email,
      customerPhone:
          customerPhone.trim().isNotEmpty ? customerPhone : stored.phone,
      paymentMode: paymentMode,
      paymentMethodId: paymentMethodId,
      categoryId: categoryId,
      trustId: trustId,
      mosqueId: mosqueId,
      subPlanId: subPlanId,
      remarks: remarks,
      description: description,
      otherCategory: otherCategory,
      clientId: clientId,
      clientSecret: clientSecret,
    );
  }

  /// Cashfree expects rupees with up to 2 decimal places (not paise).
  static double normalizeAmount(double value) {
    if (value.isNaN || value.isInfinite) return 0;
    return double.parse(value.toStringAsFixed(2));
  }

  Map<String, dynamic> toJson(String idempotencyKey) {
    final map = <String, dynamic>{
      'purpose': purpose,
      'amount': CashfreeCreateOrderRequest.normalizeAmount(amount),
      'currency': currency,
      'idempotency_key': idempotencyKey,
    };
    void put(String key, dynamic value) {
      if (value == null) return;
      if (value is String && value.trim().isEmpty) return;
      map[key] = value is String ? value.trim() : value;
    }

    put('customer_id', customerId);
    put('customer_name', customerName);
    put('customer_email', customerEmail);
    put('payment_mode', paymentMode);
    put('payment_method_id', paymentMethodId);
    put('category_id', categoryId);
    // One id is enough for the caller. Send both so Easy Split can resolve
    // the vendor (trust9 when the id is 9).
    final resolvedTrustId = trustId ?? mosqueId;
    final resolvedMosqueId = mosqueId ?? trustId;
    put('trust_id', resolvedTrustId);
    put('mosque_id', resolvedMosqueId);
    put('sub_plan_id', subPlanId);
    put('remarks', remarks);
    put('description', description);
    put('other_category', otherCategory);
    final phone = CashfreeCustomer.phoneDigits(customerPhone);
    if (phone.isNotEmpty) map['customer_phone'] = phone;
    if ((map['customer_id'] == null ||
            map['customer_id'].toString().trim().isEmpty) &&
        phone.isNotEmpty) {
      map['customer_id'] = phone;
    }
    return map;
  }
}

class CashfreeCustomer {
  final String id;
  final String name;
  final String email;
  final String phone;

  const CashfreeCustomer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

  const CashfreeCustomer.empty()
      : id = '',
        name = '',
        email = '',
        phone = '';

  /// Cashfree accepts a 10-digit Indian mobile number.
  static String phoneDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return '';
    return digits.substring(digits.length - 10);
  }

  static CashfreeCustomer fromStorage() {
    try {
      final storage = GetStorage();
      final raw = storage.read(SharedPre.userData);
      final user = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      final storedId = user['id'] ?? storage.read(SharedPre.userId) ?? '';
      final fullName = user['full_name']?.toString().trim() ?? '';
      final combined =
          '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'.trim();
      return CashfreeCustomer(
        id: storedId.toString(),
        name: fullName.isNotEmpty
            ? fullName
            : (combined.isNotEmpty
                ? combined
                : (user['name']?.toString() ?? '')),
        email: user['email']?.toString() ?? '',
        phone: (user['mobile'] ??
                user['phone'] ??
                storage.read('userPhone') ??
                '')
            .toString(),
      );
    } catch (e) {
      debugPrint('Cashfree customer lookup failed: $e');
      return const CashfreeCustomer.empty();
    }
  }
}

class CashfreePayResult {
  final CashfreePayStatus status;
  final String? orderId;
  final String? transactionId;
  final String? cfPaymentId;
  final String? message;
  final bool unauthorized;

  const CashfreePayResult({
    required this.status,
    this.orderId,
    this.transactionId,
    this.cfPaymentId,
    this.message,
    this.unauthorized = false,
  });

  factory CashfreePayResult.failed(
    String message, {
    String? orderId,
    String? transactionId,
    String? cfPaymentId,
  }) {
    return CashfreePayResult(
      status: CashfreePayStatus.failed,
      message: message,
      orderId: orderId,
      transactionId: transactionId,
      cfPaymentId: cfPaymentId,
    );
  }

  factory CashfreePayResult.unauthorized([String? orderId]) {
    return CashfreePayResult(
      status: CashfreePayStatus.failed,
      unauthorized: true,
      orderId: orderId,
      message: 'Session expired',
    );
  }

  bool get isPaid => status == CashfreePayStatus.paid && !unauthorized;
}

class CashfreeApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool unreachable;
  final bool unauthorized;

  const CashfreeApiException(
    this.message, {
    this.statusCode,
    this.unreachable = false,
    this.unauthorized = false,
  });
}

class _InFlightOrder {
  final String idempotencyKey;
  CashfreeSession? session;

  _InFlightOrder(this.idempotencyKey);
}

class _VerifySnapshot {
  final bool reachable;
  final bool unauthorized;
  final CashfreePayStatus status;
  final String? orderId;
  final String? transactionId;
  final String? cfPaymentId;
  final String? message;

  const _VerifySnapshot({
    required this.reachable,
    required this.unauthorized,
    required this.status,
    this.orderId,
    this.transactionId,
    this.cfPaymentId,
    this.message,
  });

  const _VerifySnapshot.unreachable(this.orderId)
      : reachable = false,
        unauthorized = false,
        status = CashfreePayStatus.pending,
        transactionId = null,
        cfPaymentId = null,
        message = null;
}

/// Creates a Cashfree order through the app backend, opens the official
/// web checkout, then asks the backend to verify the order.
class CashfreePaymentService {
  CashfreePaymentService({
    http.Client? httpClient,
    CashfreeCheckoutRunner? checkoutRunner,
    String? baseUrl,
  })  : _client = httpClient ?? http.Client(),
        _checkoutRunner = checkoutRunner ?? _defaultSdkCheckout,
        _baseUrl = baseUrl ?? AppConstants.BASE_URL;

  static final CashfreePaymentService instance = CashfreePaymentService();

  final http.Client _client;
  final CashfreeCheckoutRunner _checkoutRunner;
  final String _baseUrl;
  final Map<String, _InFlightOrder> _pending = {};
  bool _busy = false;

  /// [scopeKey] identifies one in-flight attempt. Repeating pay for the same
  /// key refreshes that order instead of creating another one while it is
  /// still pending or while verification cannot be reached.
  Future<CashfreePayResult> pay({
    required String token,
    required String scopeKey,
    required CashfreeCreateOrderRequest request,
  }) async {
    if (_busy) {
      return CashfreePayResult.failed('Payment already in progress');
    }
    if (token.trim().isEmpty) {
      return CashfreePayResult.failed('User token not found');
    }
    if (request.amount <= 0) {
      return CashfreePayResult.failed('Please enter a valid amount');
    }

    _busy = true;
    try {
      final prepared = _prepare(request);
      var flight = _pending[scopeKey];
      if (flight?.session != null) {
        final existing = flight!.session!;
        final verified = await _safeVerify(
          token: token,
          orderId: existing.orderId,
          purpose: prepared.purpose,
        );
        if (verified.unauthorized) {
          return CashfreePayResult.unauthorized(existing.orderId);
        }
        if (verified.status == CashfreePayStatus.paid) {
          _pending.remove(scopeKey);
          return _paidFrom(verified);
        }
        if (!verified.reachable ||
            verified.status == CashfreePayStatus.pending) {
          if (!verified.reachable) {
            return CashfreePayResult(
              status: CashfreePayStatus.pending,
              orderId: existing.orderId,
              message:
                  'Could not confirm payment. Tap pay again to refresh this order.',
            );
          }
          final sdk = await _runCheckout(existing);
          final again = await _safeVerify(
            token: token,
            orderId: existing.orderId,
            purpose: prepared.purpose,
          );
          return _finish(scopeKey, existing, sdk, again);
        }
        flight = _InFlightOrder(_newKey());
        _pending[scopeKey] = flight;
      } else {
        flight ??= _InFlightOrder(_newKey());
        _pending[scopeKey] = flight;
      }

      if (CashfreeCustomer.phoneDigits(prepared.customerPhone).isEmpty) {
        return CashfreePayResult.failed(
          'Add a 10-digit phone number in your profile before paying.',
        );
      }

      final CashfreeSession session;
      try {
        session = await _createOrder(
          token: token,
          request: prepared,
          idempotencyKey: flight.idempotencyKey,
        );
      } on CashfreeApiException catch (e) {
        if (e.unauthorized) {
          _pending.remove(scopeKey);
          return CashfreePayResult.unauthorized();
        }
        if (!e.unreachable) {
          _pending.remove(scopeKey);
        }
        return CashfreePayResult.failed(e.message);
      }
      flight.session = session;

      final sdk = await _runCheckout(session);
      final verified = await _safeVerify(
        token: token,
        orderId: session.orderId,
        purpose: prepared.purpose,
      );
      return _finish(scopeKey, session, sdk, verified);
    } finally {
      _busy = false;
    }
  }

  bool _requiresVendorSplit(String purpose) {
    return purpose == CashfreePurpose.categoryDonation ||
        purpose == CashfreePurpose.mosqueDonation ||
        purpose == CashfreePurpose.trustMembership;
  }

  CashfreeCreateOrderRequest _prepare(CashfreeCreateOrderRequest request) {
    final needsStorage = request.customerPhone.trim().isEmpty ||
        request.customerId.trim().isEmpty ||
        request.customerEmail.trim().isEmpty ||
        request.customerName.trim().isEmpty;
    final prepared =
        needsStorage ? request.filledFrom(CashfreeCustomer.fromStorage()) : request;
    final normalized = CashfreeCreateOrderRequest.normalizeAmount(prepared.amount);
    if (normalized == prepared.amount) return prepared;
    return CashfreeCreateOrderRequest(
      purpose: prepared.purpose,
      amount: normalized,
      currency: prepared.currency,
      customerId: prepared.customerId,
      customerName: prepared.customerName,
      customerEmail: prepared.customerEmail,
      customerPhone: prepared.customerPhone,
      paymentMode: prepared.paymentMode,
      paymentMethodId: prepared.paymentMethodId,
      categoryId: prepared.categoryId,
      trustId: prepared.trustId,
      mosqueId: prepared.mosqueId,
      subPlanId: prepared.subPlanId,
      remarks: prepared.remarks,
      description: prepared.description,
      otherCategory: prepared.otherCategory,
      clientId: prepared.clientId,
      clientSecret: prepared.clientSecret,
    );
  }

  Future<CashfreeSdkOutcome> _runCheckout(CashfreeSession session) async {
    try {
      return await _checkoutRunner(session);
    } catch (e) {
      return CashfreeSdkOutcome.error(e.toString());
    }
  }

  CashfreePayResult _finish(
    String scopeKey,
    CashfreeSession session,
    CashfreeSdkOutcome sdk,
    _VerifySnapshot verified,
  ) {
    if (verified.unauthorized) {
      return CashfreePayResult.unauthorized(session.orderId);
    }
    if (verified.status == CashfreePayStatus.paid) {
      _pending.remove(scopeKey);
      return _paidFrom(verified);
    }
    if (!verified.reachable || verified.status == CashfreePayStatus.pending) {
      final message = !verified.reachable
          ? 'Could not confirm payment. Tap pay again to refresh this order.'
          : sdk.completedBySdk
              ? 'Payment is pending confirmation. Tap pay again to refresh this order.'
              : (sdk.message ??
                  'Payment was not completed. Tap pay again to continue this order.');
      return CashfreePayResult(
        status: CashfreePayStatus.pending,
        orderId: session.orderId,
        transactionId: verified.transactionId,
        cfPaymentId: verified.cfPaymentId,
        message: message,
      );
    }
    _pending.remove(scopeKey);
    return CashfreePayResult.failed(
      verified.message ?? sdk.message ?? 'Payment failed',
      orderId: session.orderId,
      transactionId: verified.transactionId,
      cfPaymentId: verified.cfPaymentId,
    );
  }

  CashfreePayResult _paidFrom(_VerifySnapshot verified) {
    final transactionId = (verified.cfPaymentId?.isNotEmpty ?? false)
        ? verified.cfPaymentId
        : verified.transactionId;
    return CashfreePayResult(
      status: CashfreePayStatus.paid,
      orderId: verified.orderId,
      transactionId: transactionId,
      cfPaymentId: verified.cfPaymentId,
      message: verified.message,
    );
  }

  Future<CashfreeSession> _createOrder({
    required String token,
    required CashfreeCreateOrderRequest request,
    required String idempotencyKey,
  }) async {
    final orderAmount =
        CashfreeCreateOrderRequest.normalizeAmount(request.amount);
    if (orderAmount <= 0) {
      throw const CashfreeApiException('Enter an amount greater than zero');
    }
    if (_requiresVendorSplit(request.purpose) &&
        request.trustId == null &&
        request.mosqueId == null) {
      throw const CashfreeApiException(
        'Select a trust before paying. Vendor split needs a trust id.',
      );
    }

    final response = await _post(
      AppConstants.CASHFREE_CREATE_ORDER,
      token,
      request.toJson(idempotencyKey),
    );
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const CashfreeApiException(
        'Session expired',
        unauthorized: true,
        statusCode: 401,
      );
    }
    debugPrint(
        'Cashfree create-order ${response.statusCode} ${response.body.length > 300 ? response.body.substring(0, 300) : response.body}');
    final backendSession = _sessionFromPayload(response);
    if (backendSession != null) {
      _assertVendorSplit(request, response);
      return backendSession;
    }

    final payload = _decodePayload(response);
    final failure = payload == null ? null : _failureMessage(payload);
    final missingSession = payload != null &&
        (_findString(payload, const ['order_id', 'orderId', 'cf_order_id']) !=
                null ||
            response.statusCode >= 200 && response.statusCode < 300);
    throw CashfreeApiException(
      failure ??
          (missingSession
              ? 'Payment server did not return payment_session_id. Backend create-order must return order_id and payment_session_id (HTTP ${response.statusCode}).'
              : 'Could not create the payment order (HTTP ${response.statusCode})'),
      statusCode: response.statusCode,
      unreachable: response.statusCode >= 500 || response.statusCode == 0,
    );
  }

  CashfreeSession? _sessionFromPayload(http.Response response) {
    final payload = _decodePayload(response);
    if (payload == null) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) return null;
    final orderId = _findString(payload, const [
      'order_id',
      'orderId',
      'cf_order_id',
    ]);
    final sessionId = _findString(payload, const [
      'payment_session_id',
      'paymentSessionId',
      'payment_sessionId',
      'session_id',
    ]);
    if (orderId == null || sessionId == null) return null;
    return CashfreeSession(
      orderId: orderId,
      paymentSessionId: sessionId,
      environment: cashfreeEnvironmentFrom(
        _string(payload['environment']) ?? _string(payload['payment_mode']),
      ),
    );
  }

  void _assertVendorSplit(
    CashfreeCreateOrderRequest request,
    http.Response response,
  ) {
    if (!_requiresVendorSplit(request.purpose)) return;
    final payload = _decodePayload(response);
    final split = payload == null
        ? null
        : _findString(payload, const ['split_status', 'splitStatus']);
    final vendor = payload == null
        ? null
        : _findString(payload, const [
            'cashfree_vendor_id',
            'vendor_id',
          ]);
    debugPrint(
        'Cashfree split_status=$split vendor=$vendor purpose=${request.purpose}');
    if (split != null && split.toLowerCase() == 'applied') return;
    throw CashfreeApiException(
      split == null
          ? 'Payment server did not apply the vendor split. Checkout was not opened.'
          : 'Vendor split was not applied (split_status=$split). Checkout was not opened.',
      statusCode: response.statusCode,
    );
  }

  Future<_VerifySnapshot> _safeVerify({
    required String token,
    required String orderId,
    required String purpose,
  }) async {
    try {
      final response = await _post(
        AppConstants.CASHFREE_VERIFY_PAYMENT,
        token,
        {
          'order_id': orderId,
          'purpose': purpose,
        },
      );
      return _parseVerify(response, orderId);
    } on CashfreeApiException catch (e) {
      if (e.unauthorized) {
        return _VerifySnapshot(
          reachable: true,
          unauthorized: true,
          status: CashfreePayStatus.failed,
          orderId: orderId,
          message: e.message,
        );
      }
      return _VerifySnapshot.unreachable(orderId);
    }
  }

  _VerifySnapshot _parseVerify(http.Response response, String fallbackOrderId) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      return _VerifySnapshot(
        reachable: true,
        unauthorized: true,
        status: CashfreePayStatus.failed,
        orderId: fallbackOrderId,
        message: 'Session expired',
      );
    }
    final payload = _decodePayload(response);
    if (payload == null || response.statusCode >= 500) {
      return _VerifySnapshot.unreachable(fallbackOrderId);
    }
    final orderStatus =
        (_string(payload['order_status']) ?? _string(payload['payment_status']) ?? '')
            .toUpperCase();
    final cfPaymentId = _string(payload['cf_payment_id']) ??
        _string(payload['payment_id']) ??
        _paymentField(payload, const ['cf_payment_id', 'payment_id']);
    final bankReference = _string(payload['bank_reference']) ??
        _string(payload['bankReference']) ??
        _paymentField(payload, const ['bank_reference', 'bankReference']);
    final transactionId = cfPaymentId ??
        bankReference ??
        _string(payload['transaction_id']);
    final orderId = _string(payload['order_id']) ?? fallbackOrderId;
    final message = _string(payload['message']);
    final paid = orderStatus == 'PAID' || orderStatus == 'SUCCESS';
    if (paid) {
      return _VerifySnapshot(
        reachable: true,
        unauthorized: false,
        status: CashfreePayStatus.paid,
        orderId: orderId,
        transactionId: transactionId,
        cfPaymentId: cfPaymentId,
        message: message,
      );
    }
    final terminal = orderStatus == 'EXPIRED' ||
        orderStatus == 'TERMINATED' ||
        orderStatus == 'FAILED' ||
        orderStatus == 'CANCELLED' ||
        orderStatus == 'USER_DROPPED';
    final explicitFailure = payload['status'] == false && orderStatus.isEmpty;
    if (terminal || explicitFailure || response.statusCode >= 400) {
      return _VerifySnapshot(
        reachable: true,
        unauthorized: false,
        status: CashfreePayStatus.failed,
        orderId: orderId,
        transactionId: transactionId,
        cfPaymentId: cfPaymentId,
        message: message ?? 'Payment failed',
      );
    }
    return _VerifySnapshot(
      reachable: true,
      unauthorized: false,
      status: CashfreePayStatus.pending,
      orderId: orderId,
      transactionId: transactionId,
      cfPaymentId: cfPaymentId,
      message: message,
    );
  }

  Future<http.Response> _post(
    String path,
    String token,
    Map<String, dynamic> body,
  ) async {
    try {
      return await _client
          .post(
            Uri.parse('$_baseUrl$path'),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 60));
    } catch (e) {
      throw CashfreeApiException(
        'Connection to payment server failed',
        unreachable: true,
      );
    }
  }

  Map<String, dynamic>? _decodePayload(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return null;
      final json = Map<String, dynamic>.from(decoded);
      final data = json['data'];
      if (data is Map) {
        return {...json, ...Map<String, dynamic>.from(data)};
      }
      return json;
    } catch (_) {
      return null;
    }
  }

  String? _string(dynamic value) {
    if (value == null) return null;
    if (value is Map || value is List) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text == 'null') return null;
    return text;
  }

  String? _failureMessage(Map<String, dynamic> payload) {
    final direct = _string(payload['message']) ??
        _string(payload['msg']) ??
        _string(payload['error']);
    final errors = payload['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) {
        final text = _string(first.first);
        if (text != null) return text;
      }
      final text = _string(first);
      if (text != null) return text;
    }
    if (direct != null &&
        direct.toLowerCase() != 'the given data was invalid.') {
      return direct;
    }
    return direct;
  }

  String? _paymentField(Map<String, dynamic> payload, List<String> keys) {
    final payments = payload['payments'];
    if (payments is! List) return null;
    for (final item in payments) {
      if (item is! Map) continue;
      final value = _findString(Map<String, dynamic>.from(item), keys);
      if (value != null) return value;
    }
    return null;
  }

  String? _findString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = _string(json[key]);
      if (value != null) return value;
    }
    for (final nestedKey in const ['data', 'order', 'payment', 'result']) {
      final nested = json[nestedKey];
      if (nested is! Map) continue;
      final map = Map<String, dynamic>.from(nested);
      for (final key in keys) {
        final value = _string(map[key]);
        if (value != null) return value;
      }
    }
    return null;
  }

  String _newKey() {
    final random = Random().nextInt(1 << 32);
    return '${DateTime.now().microsecondsSinceEpoch}-$random';
  }

  static Future<CashfreeSdkOutcome> _defaultSdkCheckout(
    CashfreeSession session,
  ) async {
    final completer = Completer<CashfreeSdkOutcome>();
    void finish(CashfreeSdkOutcome outcome) {
      if (!completer.isCompleted) completer.complete(outcome);
    }

    final gateway = CFPaymentGatewayService();
    gateway.setCallback((orderId) {
      if (orderId != session.orderId) return;
      finish(const CashfreeSdkOutcome.success());
    }, (CFErrorResponse error, String orderId) {
      if (orderId.isNotEmpty && orderId != session.orderId) return;
      finish(CashfreeSdkOutcome.error(error.getMessage() ?? 'Payment failed'));
    });
    try {
      final cfSession = CFSessionBuilder()
          .setEnvironment(session.environment == CashfreeEnvironment.production
              ? CFEnvironment.PRODUCTION
              : CFEnvironment.SANDBOX)
          .setOrderId(session.orderId)
          .setPaymentSessionId(session.paymentSessionId)
          .build();
      final payment =
          CFWebCheckoutPaymentBuilder().setSession(cfSession).build();
      gateway.doPayment(payment);
    } on CFException catch (e) {
      finish(CashfreeSdkOutcome.error(e.message));
    } catch (e) {
      finish(CashfreeSdkOutcome.error(e.toString()));
    }
    return completer.future;
  }
}

CashfreeEnvironment cashfreeEnvironmentFrom(String? value) {
  final normalized = (value ?? '').toLowerCase();
  if (normalized.contains('prod') || normalized == 'live') {
    return CashfreeEnvironment.production;
  }
  return CashfreeEnvironment.sandbox;
}
