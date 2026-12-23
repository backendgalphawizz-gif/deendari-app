import 'dart:convert';

import 'package:deenverse/services/cashfree_payment_service.dart';
import 'package:deenverse/util/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  CashfreeCreateOrderRequest request({double amount = 10}) {
    return CashfreeCreateOrderRequest(
      purpose: CashfreePurpose.mosqueDonation,
      amount: amount,
      customerId: 'user-1',
      customerName: 'Test User',
      customerEmail: 'user@example.com',
      customerPhone: '9999999999',
      trustId: 5,
      clientId: AppConstants.CASHFREE_APP_ID,
      clientSecret: AppConstants.CASHFREE_SECRET_KEY,
      paymentMode: 'sandbox',
    );
  }

  bool _isBackendCreate(Uri url) =>
      url.path == AppConstants.CASHFREE_CREATE_ORDER;

  Map<String, dynamic> _paidCreateBody() {
    return {
      'status': true,
      'order_id': 'deen_5_20261124155817_0is56o',
      'payment_session_id': 'session_abc',
      'environment': 'sandbox',
      'split_status': 'applied',
      'cashfree_vendor_id': 'trust5',
      'order_amount': 10,
    };
  }

  test('paid order is accepted only after backend verification', () async {
    var creates = 0;
    var checkouts = 0;
    final client = MockClient((httpRequest) async {
      final body = jsonDecode(httpRequest.body) as Map<String, dynamic>;
      expect(httpRequest.url.host, isNot(contains('cashfree.com')));
      expect(body.containsKey('client_secret'), isFalse);
      if (_isBackendCreate(httpRequest.url)) {
        creates++;
        expect(body.containsKey('order_id'), isFalse);
        expect(body['amount'], 10);
        expect(body['purpose'], CashfreePurpose.mosqueDonation);
        expect(body['trust_id'], 5);
        expect(body['mosque_id'], 5);
        return http.Response(jsonEncode(_paidCreateBody()), 200);
      }
      expect(httpRequest.headers['Authorization'], 'Bearer token');
      expect(body['order_id'], 'deen_5_20261124155817_0is56o');
      return http.Response(
        jsonEncode({
          'status': true,
          'order_status': 'PAID',
          'transaction_id': 'txn_1',
          'cf_payment_id': 'cf_1',
        }),
        200,
      );
    });

    final service = CashfreePaymentService(
      httpClient: client,
      baseUrl: 'https://example.test',
      checkoutRunner: (session) async {
        checkouts++;
        expect(session.orderId, 'deen_5_20261124155817_0is56o');
        expect(session.paymentSessionId, 'session_abc');
        expect(session.environment, CashfreeEnvironment.sandbox);
        return const CashfreeSdkOutcome.success();
      },
    );

    final result = await service.pay(
      token: 'token',
      scopeKey: 'mosque:5:10',
      request: request(),
    );

    expect(result.isPaid, isTrue);
    expect(result.transactionId, 'cf_1');
    expect(result.cfPaymentId, 'cf_1');
    expect(creates, 1);
    expect(checkouts, 1);
  });

  test('typed amount is sent to backend create-order', () async {
    double? sentAmount;
    final client = MockClient((httpRequest) async {
      expect(httpRequest.url.host, isNot(contains('cashfree.com')));
      if (_isBackendCreate(httpRequest.url)) {
        final body = jsonDecode(httpRequest.body) as Map<String, dynamic>;
        sentAmount = (body['amount'] as num?)?.toDouble();
        return http.Response(
          jsonEncode({
            'order_id': 'order_amt',
            'payment_session_id': 'session_amt',
            'environment': 'sandbox',
            'split_status': 'applied',
            'amount': sentAmount,
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({'status': true, 'order_status': 'ACTIVE'}),
        200,
      );
    });

    final service = CashfreePaymentService(
      httpClient: client,
      baseUrl: 'https://example.test',
      checkoutRunner: (_) async => const CashfreeSdkOutcome.success(),
    );

    await service.pay(
      token: 'token',
      scopeKey: 'amount-1',
      request: request(amount: 1),
    );

    expect(sentAmount, 1);
  });

  test('sdk success without PAID status does not count as paid', () async {
    final client = MockClient((httpRequest) async {
      if (_isBackendCreate(httpRequest.url)) {
        return http.Response(
          jsonEncode({
            'order_id': 'order_pending',
            'payment_session_id': 'session_pending',
            'environment': 'production',
            'split_status': 'applied',
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'status': true,
          'order_status': 'ACTIVE',
        }),
        200,
      );
    });

    final service = CashfreePaymentService(
      httpClient: client,
      baseUrl: 'https://example.test',
      checkoutRunner: (session) async {
        expect(session.environment, CashfreeEnvironment.production);
        return const CashfreeSdkOutcome.success();
      },
    );

    final result = await service.pay(
      token: 'token',
      scopeKey: 'pending-order',
      request: request(),
    );

    expect(result.isPaid, isFalse);
    expect(result.status, CashfreePayStatus.pending);
    expect(result.orderId, 'order_pending');
  });

  test('verification failure keeps the same order for a later refresh',
      () async {
    var creates = 0;
    var checkouts = 0;
    var verifies = 0;
    final client = MockClient((httpRequest) async {
      if (_isBackendCreate(httpRequest.url)) {
        creates++;
        return http.Response(
          jsonEncode({
            'order_id': 'order_retry',
            'payment_session_id': 'session_retry',
            'environment': 'sandbox',
            'split_status': 'applied',
          }),
          200,
        );
      }
      verifies++;
      if (verifies == 1) {
        return http.Response('unavailable', 503);
      }
      return http.Response(
        jsonEncode({
          'order_status': 'PAID',
          'transaction_id': 'txn_retry',
          'order_id': 'order_retry',
        }),
        200,
      );
    });

    final service = CashfreePaymentService(
      httpClient: client,
      baseUrl: 'https://example.test',
      checkoutRunner: (_) async {
        checkouts++;
        return const CashfreeSdkOutcome.success();
      },
    );

    final first = await service.pay(
      token: 'token',
      scopeKey: 'retry-scope',
      request: request(),
    );
    expect(first.status, CashfreePayStatus.pending);
    expect(first.isPaid, isFalse);

    final second = await service.pay(
      token: 'token',
      scopeKey: 'retry-scope',
      request: request(),
    );

    expect(second.isPaid, isTrue);
    expect(second.transactionId, 'txn_retry');
    expect(creates, 1);
    expect(checkouts, 1);
  });

  test('missing payment session does not open checkout', () async {
    var checkouts = 0;
    final client = MockClient((httpRequest) async {
      return http.Response(jsonEncode({'order_id': 'order_only'}), 200);
    });
    final service = CashfreePaymentService(
      httpClient: client,
      baseUrl: 'https://example.test',
      checkoutRunner: (_) async {
        checkouts++;
        return const CashfreeSdkOutcome.success();
      },
    );

    final result = await service.pay(
      token: 'token',
      scopeKey: 'missing-session',
      request: request(),
    );

    expect(result.isPaid, isFalse);
    expect(result.status, CashfreePayStatus.failed);
    expect(result.message, contains('payment_session_id'));
    expect(checkouts, 0);
  });

  test('environment defaults to sandbox unless production is explicit', () {
    expect(cashfreeEnvironmentFrom(null), CashfreeEnvironment.sandbox);
    expect(cashfreeEnvironmentFrom('sandbox'), CashfreeEnvironment.sandbox);
    expect(cashfreeEnvironmentFrom('production'), CashfreeEnvironment.production);
    expect(cashfreeEnvironmentFrom('live'), CashfreeEnvironment.production);
  });

  test('missing vendor split does not open checkout', () async {
    var checkouts = 0;
    final client = MockClient((httpRequest) async {
      expect(httpRequest.url.path, AppConstants.CASHFREE_CREATE_ORDER);
      return http.Response(
        jsonEncode({
          'order_id': 'deen_5_20261124155817_0is56o',
          'payment_session_id': 'session_no_split',
          'environment': 'sandbox',
          'split_status': 'skipped',
        }),
        200,
      );
    });
    final service = CashfreePaymentService(
      httpClient: client,
      baseUrl: 'https://example.test',
      checkoutRunner: (_) async {
        checkouts++;
        return const CashfreeSdkOutcome.success();
      },
    );

    final result = await service.pay(
      token: 'token',
      scopeKey: 'no-split',
      request: request(),
    );

    expect(result.isPaid, isFalse);
    expect(result.message, contains('split_status'));
    expect(checkouts, 0);
  });

  test('split purpose without a trust does not call create-order', () async {
    var calls = 0;
    final client = MockClient((httpRequest) async {
      calls++;
      return http.Response('{}', 500);
    });
    final service = CashfreePaymentService(
      httpClient: client,
      baseUrl: 'https://example.test',
      checkoutRunner: (_) async => const CashfreeSdkOutcome.success(),
    );

    final result = await service.pay(
      token: 'token',
      scopeKey: 'no-trust',
      request: const CashfreeCreateOrderRequest(
        purpose: CashfreePurpose.categoryDonation,
        amount: 500,
        customerId: '5',
        customerName: 'Test User',
        customerPhone: '9999999999',
      ),
    );

    expect(result.isPaid, isFalse);
    expect(result.message, contains('trust'));
    expect(calls, 0);
  });
}
