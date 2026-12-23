import 'dart:convert';
import 'package:deenverse/services/cashfree_payment_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../data/model/membership_model.dart';
import '../../../helper/auth_service.dart';
import '../../../util/shard_prefrences.dart';
import '../../../util/app_constants.dart';
import '../../../controller/addto_member_controller.dart';
import 'add_member_screen.dart';
import 'memberpayment_history.dart';
import '../../base/custom_snackbar.dart';

const Color _kGreen = Color(0xFF065B24);

class MembershipDetailScreen extends StatefulWidget {
  final MembershipModel membership;
  const MembershipDetailScreen({super.key, required this.membership});

  @override
  State<MembershipDetailScreen> createState() => _MembershipDetailScreenState();
}

class _MembershipDetailScreenState extends State<MembershipDetailScreen> {
  final TextEditingController _customAmountController = TextEditingController();
  final TextEditingController _customRemarkController = TextEditingController();

  // ── Local member list (shown in UI) ──────────────────────────────────────
  late List<FamilyListMember> _members;
  bool _isRefreshing = false;

  // Derived flags (use passed model values as fallback) ─────────────────────
  late bool _canPayNow;
  late bool _customAllowed;
  late double? _monthlyContribution;

  bool _paymentInProgress = false;

  @override
  void initState() {
    super.initState();
    _members = [];
    _initMembers();
    _refreshMemberList();

    // Initialize derived flags from passed membership model so UI shows
    // Pay/Amount controls even if the model flags are false when coming from
    // a lightweight source (like MyTrustsPage).
    final m = widget.membership;
    _monthlyContribution = m.monthlyContribution ?? m.monthlyFee ?? 0;
    _canPayNow = m.canPayNow ||
        ((_monthlyContribution ?? 0) > 0) ||
        ((m.balanceAmount ?? 0) > 0);
    _customAllowed = m.customAmountAllowed ||
        (m.nextSuggestedAmount != null) ||
        ((m.balanceAmount ?? 0) > 0);
  }

  FamilyListMember _toFamilyListMember(MemberPerson p) {
    final parts = (p.name ?? '').trim().split(' ');
    final first = parts.isNotEmpty ? parts.first : '';
    final last = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    return FamilyListMember(
      id: p.id,
      firstName: first,
      lastName: last,
      fullName: p.name,
      phone: p.phone,
      gender: p.gender,
      relationWithUser: p.relation,
      dob: p.dob,
      photo: p.photo,
      areaName: p.areaName,
      pinCode: p.pinCode,
      city: p.city,
      district: p.district,
      state: p.state,
      profileType: p.profileType,
      education: p.education,
      docName: p.docName,
      ownershipType: p.ownershipType,
      docFileFront: p.docFileFront,
      docFileBack: p.docFileBack,
    );
  }

  void _initMembers() {
    final m = widget.membership;
    _members = [
      if (m.primaryMember != null) _toFamilyListMember(m.primaryMember!),
      ...m.familyMembers.map(_toFamilyListMember),
    ];
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    _customRemarkController.dispose();
    super.dispose();
  }

  Future<String> get _token async =>
      await SharedPre.getStringValue(SharedPre.userToken);

  // ── Refresh member list from /api/family/list ─────────────────────────────
  Future<void> _refreshMemberList() async {
    if (!mounted) return;
    setState(() => _isRefreshing = true);
    try {
      final token = await _token;

      // mosque_id is REQUIRED — pass the current trust/mosque id
      final listUri = Uri.parse(
        '${AppConstants.BASE_URL}/api/family/list'
        '?mosque_id=${widget.membership.trustId}',
      );
      final listResp = await http.get(
        listUri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('FamilyList status: ${listResp.statusCode}');
      debugPrint('FamilyList body: ${listResp.body}');

      // Auto-logout on 401/403
      if (listResp.statusCode == 401 || listResp.statusCode == 403) {
        AuthService.handleUnauthorized();
        return;
      }

      if (listResp.statusCode == 200) {
        final decoded = jsonDecode(listResp.body);
        List<dynamic> list = [];
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map && decoded['data'] is List) {
          list = decoded['data'] as List;
        }

        if (mounted) {
          setState(() {
            _members = list
                .map(
                    (e) => FamilyListMember.fromJson(e as Map<String, dynamic>))
                .toList();
          });
        }
        return;
      }

      final detailResp = await http.get(
        Uri.parse(
            '${AppConstants.BASE_URL}/api/membership/detail/${widget.membership.trustId}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (detailResp.statusCode == 200) {
        final body = jsonDecode(detailResp.body);
        if (body['status'] == true && body['data'] != null) {
          final mm = body['data']['members'] as Map<String, dynamic>? ?? {};
          FamilyListMember? primary;
          if (mm['primary_member'] != null) {
            primary = FamilyListMember.fromJson(
                mm['primary_member'] as Map<String, dynamic>);
          }
          final family = (mm['family_members'] as List? ?? [])
              .map((e) => FamilyListMember.fromJson(e as Map<String, dynamic>))
              .toList();

          if (mounted) {
            setState(() {
              _members = [if (primary != null) primary, ...family];
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Refresh error: $e');
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  // ── Open Add Member ───────────────────────────────────────────────────────
  Future<void> _openAddMember() async {
    final result = await Get.to<bool>(
      () => AddFamilyMemberScreen(trustId: widget.membership.trustId),
      transition: Transition.rightToLeft,
    );
    if (result == true) await _refreshMemberList();
  }

  // ── Open Edit Member ──────────────────────────────────────────────────────
  Future<void> _openEditMember(FamilyListMember member) async {
    final editMember = FamilyListMember(
      id: member.id,
      firstName: member.firstName ?? '',
      lastName: member.lastName ?? '',
      fullName: member.fullName,
      phone: member.phone,
      gender: member.gender,
      relationWithUser: member.relationWithUser,
      dob: member.dob,
      photo: member.photo,
      areaName: member.areaName,
      pinCode: member.pinCode,
      city: member.city,
      district: member.district,
      state: member.state,
      profileType: member.profileType,
      education: member.education,
      docName: member.docName,
      ownershipType: member.ownershipType,
      docFileFront: member.docFileFront,
      docFileBack: member.docFileBack,
    );

    final result = await Get.to<bool>(
      () => AddFamilyMemberScreen(
        trustId: widget.membership.trustId,
        existingMember: editMember,
      ),
      transition: Transition.rightToLeft,
    );
    if (result == true) await _refreshMemberList();
  }

  // ── Delete member — DELETE /api/family/delete/{id} (token in header) ──────
  Future<void> _deleteMember(FamilyListMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Delete Member".tr,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        content: Text(
            '${"delete_confirm_msg".tr.replaceAll("{name}", member.fullName ?? "this member")}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text("Cancel".tr,
                  style: const TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            child:
                Text("Delete".tr, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    // Optimistic remove
    // setState(() => _members.removeWhere((m) => m.id == member.id));

    try {
      final token = await _token;
      // mosque_id is REQUIRED by the API — append as query param
      final deleteUri = Uri.parse(
        '${AppConstants.BASE_URL}/api/family/delete/${member.id}'
        '?mosque_id=${widget.membership.trustId}',
      );
      final resp = await http.delete(
        deleteUri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      debugPrint(
          'Delete[${member.id}] mosque_id=${widget.membership.trustId} status:${resp.statusCode} body:${resp.body}');
      if (resp.statusCode == 401 || resp.statusCode == 403) {
        AuthService.handleUnauthorized();
        return;
      }
      final body = jsonDecode(resp.body);
      final msg = body['message']?.toString() ?? '';
      final ok = resp.statusCode == 200 &&
          (body['status'] == true ||
              msg.toLowerCase().contains('removed') ||
              msg.toLowerCase().contains('success'));

      if (ok) {
        showCustomSnackBar(msg.isNotEmpty ? msg : 'Member deleted successfully',
            isError: false);
        await _refreshMemberList();
      } else {
        showCustomSnackBar(msg.isNotEmpty ? msg : 'Could not delete member');
      }
    } catch (e) {
      debugPrint('Delete error: $e');
      // await _refreshMemberList();
    }
  }

  Future<void> _openCashfreeCheckout() async {
    if (_paymentInProgress) return;

    final m = widget.membership;

    final double due = (m.balanceAmount ?? 0).toDouble();
    if (due <= 0) {
      showCustomSnackBarWithTitle('Error'.tr, 'Due amount is less'.tr,
          isError: true);
      return;
    }

    final customText = _customAmountController.text.trim();
    if (_customAllowed && customText.isEmpty) {
      showCustomSnackBar('Amount Required'.tr, isError: true);
      return;
    }
    double amount = _customAllowed && customText.isNotEmpty
        ? (double.tryParse(customText) ?? (_monthlyContribution ?? 0))
        : (_monthlyContribution ?? 0);
    final double max = m.balanceAmount ?? 0;
    if (_customAllowed && amount > max && max > 0) {
      showCustomSnackBar(
          'amount_exceeds_max'.tr.replaceAll('{max}', max.toStringAsFixed(0)),
          isError: true);
      return;
    }

    setState(() => _paymentInProgress = true);
    final token = await _token;
    try {
      final result = await CashfreePaymentService.instance.pay(
        token: token,
        scopeKey: 'trust_membership:${m.trustId}:$amount',
        request: CashfreeCreateOrderRequest(
          purpose: CashfreePurpose.trustMembership,
          amount: amount,
          trustId: m.trustId,
          mosqueId: m.trustId,
          description: m.displayName ?? m.name ?? 'Membership Payment',
          remarks: _customRemarkController.text.trim().isNotEmpty
              ? _customRemarkController.text.trim()
              : null,
        ),
      );
      if (!mounted) return;
      if (result.unauthorized) {
        AuthService.handleUnauthorized();
        return;
      }
      if (result.isPaid) {
        await _callPaymentApi(
          transactionId: result.transactionId ?? '',
          orderId: result.orderId ?? '',
          cfPaymentId: result.cfPaymentId,
          status: 'success',
        );
        return;
      }
      if (result.status == CashfreePayStatus.failed) {
        if ((result.orderId ?? '').isNotEmpty) {
          await _callPaymentApi(
            transactionId: result.transactionId ?? '',
            orderId: result.orderId ?? '',
            cfPaymentId: result.cfPaymentId,
            status: 'failed',
          );
        } else {
          showCustomSnackBar(result.message ?? 'Payment failed', isError: true);
        }
        return;
      }
      showCustomSnackBar(
        result.message ??
            'Payment is pending. Tap pay again to refresh this order.',
        isError: true,
      );
    } catch (e) {
      debugPrint('Cashfree membership error: $e');
      showCustomSnackBarWithTitle(
          'Error', 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _paymentInProgress = false);
    }
  }

  Future<void> _callPaymentApi({
    required String transactionId,
    required String orderId,
    String? cfPaymentId,
    required String status,
  }) async {
    final m = widget.membership;
    final customText = _customAmountController.text.trim();
    double amount = _customAllowed && customText.isNotEmpty
        ? (double.tryParse(customText) ?? (_monthlyContribution ?? 0))
        : (_monthlyContribution ?? 0);
    final token = await _token;
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.BASE_URL}/api/trust/payment'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'trust_id': m.trustId,
          'mosque_id': m.trustId,
          'amount': amount.toInt(),
          'transaction_id': transactionId,
          'order_id': orderId,
          if (cfPaymentId != null && cfPaymentId.isNotEmpty)
            'cf_payment_id': cfPaymentId,
          'payment_method': 'cashfree',
          'payment_status': status,
          'remarks': _customRemarkController.text.trim().isNotEmpty
              ? _customRemarkController.text.trim()
              : null,
        }),
      );
      if (response.statusCode == 401 || response.statusCode == 403) {
        AuthService.handleUnauthorized();
        return;
      }
      final rb = jsonDecode(response.body);
      final msg = rb['message']?.toString() ?? '';
      if (response.statusCode == 200 && status == 'success') {
        _showThankYouDialog(msg);
      } else {
        showCustomSnackBarWithTitle(
            status == 'failed' ? 'payment_failed_title'.tr : 'Error'.tr,
            msg.isNotEmpty ? msg : 'Something went wrong'.tr);
      }
    } catch (e) {
      showCustomSnackBarWithTitle(
          'Error', 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _paymentInProgress = false);
    }
  }

  void _showThankYouDialog(String apiMessage) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                  color: Color(0xFFE8F3ED), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded,
                  color: _kGreen, size: 48),
            ),
            const SizedBox(height: 20),
            Text('Thank You! 🎉',
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 10),
            Text(
              apiMessage.isNotEmpty
                  ? apiMessage
                  : '${"Your payment was successful.".tr}\n${"JazakAllah Khair!".tr}',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, color: Colors.grey.shade600, height: 1.5),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: _kGreen,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                child: Text('View Membership'.tr,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTrustCard(),
                const SizedBox(height: 16),
                _buildPaymentSummaryCards(),
                const SizedBox(height: 16),
                _buildMonthlyContributionRow(),
                const SizedBox(height: 12),
                // Show custom amount field only if balance > 0 and custom amounts are allowed
                if ((widget.membership.balanceAmount ?? 0) > 0 &&
                    _customAllowed)
                  _buildCustomAmountField(),
                const SizedBox(height: 16),
                if ((widget.membership.balanceAmount ?? 0) > 0 &&
                    _customAllowed)
                  _buildCustomRemarkField(),
                const SizedBox(height: 16),
                // Show Pay Now button only if there is a balance to pay
                if ((widget.membership.balanceAmount ?? 0) > 0 && _canPayNow)
                  _buildPayNowButton(),
                if ((widget.membership.balanceAmount ?? 0) > 0 && _canPayNow)
                  const SizedBox(height: 10),
                // View Payment History button
                _buildViewPaymentHistoryButton(),
                const SizedBox(height: 16),

                const SizedBox(height: 24),
                _buildMembersSection(),
                // const SizedBox(height: 24),
                // _buildPaymentHistory(),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        image: const DecorationImage(
            image: AssetImage('assets/icon/appbarbackground.png'),
            fit: BoxFit.cover),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 4))
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 56,
          child: Stack(alignment: Alignment.center, children: [
            Positioned(
                left: 4,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.black, size: 22),
                  onPressed: () => Get.back(),
                )),
            Text("Membership Details".tr,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black)),
            // const Positioned(
            //     right: 12,
            //     child: Icon(Icons.star, color: Colors.amber, size: 28)),
          ]),
        ),
      ),
    );
  }

  Widget _buildTrustCard() {
    final m = widget.membership;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F3ED),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB2D8BE)),
      ),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 52,
            height: 52,
            color: Colors.grey[200],
            child: m.imageUrl != null
                ? Image.network(m.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.mosque, color: Colors.grey))
                : const Icon(Icons.mosque, color: Colors.grey),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.displayName ?? m.name ?? '',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 2),
            Text('${m.city ?? ''}, ${m.state ?? ''}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildPaymentSummaryCards() {
    final m = widget.membership;
    return Row(children: [
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8EC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFE0A3)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    color: const Color(0xFFFFE0A3),
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.account_balance_wallet,
                    color: Color(0xFFD79207), size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text("TOTAL AMOUNT PAID".tr,
                      style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600))),
            ]),
            const SizedBox(height: 8),
            Text("₹${m.lifetimeContributions?.toStringAsFixed(0) ?? '0'}",
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 2),
            Text("Lifetime contributions".tr,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
          ]),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFCDD2)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    color: const Color(0xFFFFCDD2),
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.receipt_long,
                    color: Colors.redAccent, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text("TOTAL DUE AMOUNT".tr,
                      style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600))),
            ]),
            const SizedBox(height: 8),
            Text("₹${m.balanceAmount?.toStringAsFixed(0) ?? '0'}",
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 2),
            Text("${"Includes pending".tr} ${"current".tr}",
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
          ]),
        ),
      ),
    ]);
  }

  Widget _buildMonthlyContributionRow() {
    final m = widget.membership;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Monthly Contribution".tr,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge?.color)),
        Text("₹${m.monthlyContribution?.toStringAsFixed(0) ?? '0'}",
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
      ],
    );
  }

  Widget _buildCustomAmountField() {
    final double max = widget.membership.balanceAmount ?? 0;
    return TextField(
      controller: _customAmountController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText:
            "enter_amount_hint".tr.replaceAll('{max}', max.toStringAsFixed(0)),
        hintStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: Icon(Icons.currency_rupee, color: Colors.grey.shade400),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kGreen)),
      ),
    );
  }

  Widget _buildCustomRemarkField() {
    final double max = widget.membership.balanceAmount ?? 0;
    return TextField(
      controller: _customRemarkController,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        hintText: "Enter Remark (Optional)".tr,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        // prefixIcon: Icon(Icons.currency_rupee, color: Colors.grey.shade400),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kGreen)),
      ),
    );
  }

  Widget _buildPayNowButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _paymentInProgress ? null : _openCashfreeCheckout,
        icon: _paymentInProgress
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : const Icon(Icons.credit_card, color: Colors.white, size: 18),
        label: Text("Pay Now".tr,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15)),
        style: ElevatedButton.styleFrom(
          backgroundColor: _kGreen,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildViewPaymentHistoryButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          Get.to(() => PaymentHistoryScreen());
        },
        icon: const Icon(Icons.history, color: _kGreen, size: 18),
        label: Text("View Payment History".tr,
            style: const TextStyle(
                color: _kGreen, fontWeight: FontWeight.w600, fontSize: 15)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: _kGreen, width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  // ── Members Section ────────────────────────────────────────────────────────
  Widget _buildMembersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Members".tr,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color)),
            _isRefreshing
                ? const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: _kGreen, strokeWidth: 2)),
                  )
                : ElevatedButton.icon(
                    onPressed: _openAddMember,
                    icon: const Icon(Icons.add, size: 16, color: Colors.white),
                    label: Text("Add Member".tr,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kGreen,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
          ],
        ),
        const SizedBox(height: 8),
        if (_members.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text("No members yet".tr,
                  style: TextStyle(color: Colors.grey.shade400)),
            ),
          )
        else
          ..._members.map((m) => _buildMemberTile(m)),
      ],
    );
  }

  Widget _buildMemberTile(FamilyListMember member) {
    final displayName =
        (member.fullName?.trim().isNotEmpty == true) ? member.fullName! : '';
    final gender = _capitalize(member.gender ?? '');
    final age = (member.dob != null && member.dob!.isNotEmpty)
        ? ' ${_calculateAge(member.dob!)}'
        : '';
    final relation = _capitalize(member.relationWithUser ?? '');
    final subtitle =
        [age, gender, relation].where((s) => s.isNotEmpty).join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0xFFE8F3ED),
          backgroundImage:
              member.photo != null ? NetworkImage(member.photo!) : null,
          child: member.photo == null
              ? Icon(
                  (member.gender ?? '').toLowerCase() == 'female'
                      ? Icons.person
                      : Icons.person_outline,
                  color: _kGreen)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(displayName,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            ],
          ]),
        ),
        IconButton(
          onPressed: () => _openEditMember(member),
          icon: const Icon(Icons.edit, color: Colors.grey, size: 18),
          tooltip: "Edit".tr,
        ),
        IconButton(
          onPressed: () => _deleteMember(member),
          icon: const Icon(Icons.delete_outline,
              color: Colors.redAccent, size: 18),
          tooltip: "Delete Member".tr,
        ),
      ]),
    );
  }

  // ── Payment History ────────────────────────────────────────────────────────
  Widget _buildPaymentHistory() {
    final history = widget.membership.paymentHistory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Payment History".tr,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color)),
            TextButton(
                onPressed: () {},
                child: Text("View All".tr,
                    style: const TextStyle(color: Colors.green, fontSize: 13))),
          ],
        ),
        const SizedBox(height: 8),
        history.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text("No payment history yet".tr,
                      style: TextStyle(color: Colors.grey.shade400)),
                ),
              )
            : Column(
                children: history
                    .map((e) =>
                        _buildPaymentHistoryTile(e as Map<String, dynamic>))
                    .toList(),
              ),
      ],
    );
  }

  Widget _buildPaymentHistoryTile(Map<String, dynamic> item) {
    final bool isSuccess = item['status'] == 'success';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
      ),
      child: Row(children: [
        Icon(
          isSuccess ? Icons.check_circle : Icons.access_time,
          color: isSuccess ? Colors.green : Colors.orange,
          size: 28,
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("₹${item['amount'] ?? '--'}",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Text(item['date'] ?? '',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(
            isSuccess ? "Success".tr : "Pending".tr,
            style: TextStyle(
                color: isSuccess ? Colors.green : Colors.orange,
                fontWeight: FontWeight.w600,
                fontSize: 12),
          ),
          Text("Receipt".tr,
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.blue.shade400,
                  decoration: TextDecoration.underline)),
        ]),
      ]),
    );
  }

  int _calculateAge(String dob) {
    try {
      final parts = dob.split('-');
      if (parts.length != 3) return 0;
      final d = DateTime(
          int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      final today = DateTime.now();
      int age = today.year - d.year;
      if (today.month < d.month ||
          (today.month == d.month && today.day < d.day)) {
        age -= 1;
      }
      return age;
    } catch (_) {
      return 0;
    }
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
