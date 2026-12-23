// my_trusts_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../../../data/model/membership_model.dart';
import '../../../data/model/membershippayment_model.dart';
import '../../../helper/auth_interceptor.dart';
import '../../../util/app_constants.dart';
import '../../../util/shard_prefrences.dart';
import 'membership_detail_screen.dart';

class MyTrustsPage extends StatefulWidget {
  final bool appBackButton;
  const MyTrustsPage({super.key, this.appBackButton = false});

  @override
  State<MyTrustsPage> createState() => _MyTrustsPageState();
}

class _MyTrustsPageState extends State<MyTrustsPage> {
  // ─── Colours ──────────────────────────────────────────────────────────────
  static const Color _bg = Color(0xFFF9FAFC);
  static const Color _cardBg = Colors.white;
  static const Color _textDark = Color(0xFF1E293B);
  static const Color _textLight = Color(0xFF94A3B8);
  static const Color _primaryGreen = Color(0xFF059669);
  static const Color _paidBg = Color(0xFFECFDF5);
  static const Color _paidText = Color(0xFF10B981);
  static const Color _dueBg = Color(0xFFFFFBEB);
  static const Color _dueText = Color(0xFFD97706);
  static const Color _greyContainer = Color(0xFFF8FAFC);

  List<TrustModel> _trusts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchTrusts();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // API Call
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _fetchTrusts() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      final headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final client = DioFactory.create();
      final url = '${AppConstants.BASE_URL}/api/trust/my';
      final response = await client.request(
        url,
        options: dio.Options(method: 'GET', headers: headers),
      );
      print('mytywfiweftoken:_____${token}______');
      print('apimytrysthjh:_____${url}______');

      if (response.statusCode == 200) {
        // Parse via MyTrustsResponse wrapper
        final parsed = MyTrustsResponse.fromJson(
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : Map<String, dynamic>.from(response.data),
        );
        setState(() {
          _trusts = parsed.data.trusts;
          _loading = false;
        });
      } else {
        setState(() {
          _error = response.statusMessage ?? 'Failed to load data';
          _loading = false;
        });
      }
    } on dio.DioException catch (e) {
      setState(() {
        final respData = e.response?.data;
        _error = respData is Map
            ? (respData['message'] ?? respData.toString())
            : (e.message ?? 'Connection Error');
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'An unexpected error occurred.';
        _loading = false;
      });
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // AppBar
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCustomHeader() {
    return Container(
      width: double.infinity,
      padding:
          EdgeInsets.only(top: MediaQuery.of(context).padding.top, bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2)),
        ],
        image: const DecorationImage(
          image: AssetImage('assets/icon/appbarbackground.png'),
          fit: BoxFit.cover,
          opacity: 0.2,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'My Trusts'.tr,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          if (widget.appBackButton)
            Positioned(
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios,
                    color: Colors.black, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Card
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTrustCard(TrustModel trust) {
    return GestureDetector(
      onTap: () async {
        // Pass trust data to detail screen
        await Get.to(() => MembershipDetailScreen(
                membership: MembershipModel(
              trustId: trust.id,
              trustCode: trust.trustId,
              name: trust.name,
              displayName: trust.displayName,
              imageUrl: trust.imageUrl,
              city: trust.location.city,
              state: trust.location.state,
              address: trust.location.address,
              // Map payment summary -> membership payment fields so the detail
              // screen shows monthly_fee, total paid and due amounts when
              // navigated from MyTrustsPage.
              monthlyFee: (trust.paymentSummary.monthlyFee != null)
                  ? trust.paymentSummary.monthlyFee
                  : null,
              monthlyContribution: trust.paymentSummary.monthlyFee,
              monthsCount: trust.paymentSummary.monthsCount,
              totalAmountPaid: trust.paymentSummary.totalPaid,
              totalAmountDue: trust.paymentSummary.totalDue,
              balanceAmount: trust.paymentSummary.dueAmount,
              lifetimeContributions: trust.paymentSummary.totalPaid,
              // basic members count - UI can show linked members count
              totalMembers: trust.linkedMembersCount,
              // keep optional lists empty; MembershipDetailScreen will refresh
              // lists from API if needed
              familyMembers: const [],
              paymentHistory: const [],
            )));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTrustHeaderInfo(trust),
            const SizedBox(height: 16),
            _buildFinancialSummary(trust),
            const SizedBox(height: 16),
            _buildLinkedMembers(trust),
            const SizedBox(height: 16),
            _buildPrayerTimesSection(trust),
            const SizedBox(height: 12),
            _buildTrustTypesAndMembership(trust),
          ],
        ),
      ),
    );
  }

  // ─── 1. Header Info ───────────────────────────────────────────────────────
  Widget _buildTrustHeaderInfo(TrustModel trust) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Trust Image
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 80,
            height: 80,
            color: Colors.grey.shade200,
            child: trust.imageUrl != null && trust.imageUrl!.isNotEmpty
                ? Image.network(
                    trust.imageUrl!, // already full URL from API
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.mosque, color: Colors.grey, size: 36),
                  )
                : const Icon(Icons.mosque, color: Colors.grey, size: 36),
          ),
        ),
        const SizedBox(width: 14),
        // Text Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trust Name + ID
              Text(
                trust.displayName,
                style: const TextStyle(
                    color: _textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    height: 1.2),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                trust.trustId,
                style: const TextStyle(color: _textLight, fontSize: 11),
              ),
              const SizedBox(height: 6),
              // Location
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 14, color: _textLight),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      trust.locationText ??
                          '${trust.location.city.toString()}, ${trust.location.state.toString()}',
                      style: const TextStyle(color: _textLight, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Distance (if available)
              // Row(
              //   children: [
              //     const Icon(Icons.near_me_outlined,
              //         size: 14, color: _textLight),
              //     const SizedBox(width: 4),
              //     Builder(builder: (context) {
              //       // Build a localized distance label:
              //       // - If trust.distanceText provided by API, use it directly
              //       // - Else if distanceKm available, show "{value} km away" using translation key
              //       // - Otherwise show a localized fallback for "Distance"
              //       final String distanceLabel = trust.distanceText ??
              //           (trust.distanceKm != null
              //               ? '${trust.distanceKm!.toStringAsFixed(1)} ${'km_away'.tr}'
              //               : 'distance'.tr);
              //
              //       return Text(
              //         distanceLabel,
              //         style: const TextStyle(color: _textLight, fontSize: 12),
              //       );
              //     }),
              //   ],
              // ),
              const SizedBox(height: 4),
              // Membership status badge
              _buildMembershipBadge(trust.membership.status),
            ],
          ),
        ),
        // Primary / Star Icon
        IconButton(
          constraints: const BoxConstraints(),
          padding: EdgeInsets.zero,
          icon: Icon(
            trust.isPrimary ? Icons.star_rounded : Icons.star_border_rounded,
            color: trust.isPrimary ? Colors.amber : _textLight,
            size: 28,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildMembershipBadge(String status) {
    final isApproved = status.toLowerCase() == 'approved';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isApproved ? const Color(0xFFECFDF5) : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase().tr,
        style: TextStyle(
          color: isApproved ? const Color(0xFF059669) : const Color(0xFFD97706),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // ─── 2. Financial Summary (Dynamic from API) ──────────────────────────────
  Widget _buildFinancialSummary(TrustModel trust) {
    final payment = trust.paymentSummary;
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
                color: _paidBg, borderRadius: BorderRadius.circular(10)),
            child: Column(
              children: [
                Text('TOTAL PAID'.tr,
                    style: TextStyle(
                        color: _paidText.withValues(alpha: 0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Text(
                  payment.totalPaidText,
                  style: const TextStyle(
                      color: _paidText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
                color: _dueBg, borderRadius: BorderRadius.circular(10)),
            child: Column(
              children: [
                Text('DUE AMOUNT'.tr,
                    style: TextStyle(
                        color: _dueText.withValues(alpha: 0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Text(
                  payment.dueAmountText,
                  style: const TextStyle(
                      color: _dueText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── 3. Linked Members (Dynamic from API) ────────────────────────────────
  Widget _buildLinkedMembers(TrustModel trust) {
    final members = trust.linkedMembers;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: _greyContainer, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('LINKED MEMBERS'.tr,
                  style: const TextStyle(
                      color: _textLight,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5)),
              Text(
                '${trust.linkedMembersCount} ${'Members'.tr}',
                style: const TextStyle(
                    color: _primaryGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (members.isEmpty)
            Text('No members linked'.tr,
                style: const TextStyle(color: _textLight, fontSize: 13))
          else
            ...members.asMap().entries.map((entry) {
              final m = entry.value;
              return Padding(
                padding: EdgeInsets.only(top: entry.key == 0 ? 0 : 8),
                child: _buildMemberRow(m),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildMemberRow(LinkedMember member) {
    return Row(
      children: [
        // Avatar
        CircleAvatar(
          radius: 16,
          backgroundColor: const Color(0xFFE2E8F0),
          backgroundImage:
              member.photo != null ? NetworkImage(member.photo!) : null,
          child: member.photo == null
              ? Text(
                  member.displayName.isNotEmpty
                      ? member.displayName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                      color: _textDark,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                )
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member.displayName,
                style: const TextStyle(
                    color: _textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
              if (member.age != null || member.gender != null)
                Text(
                  [
                    if (member.age != null) '${member.age} ${'yrs'.tr}',
                    if (member.gender != null) member.gender!,
                  ].join(', '),
                  style: const TextStyle(color: _textLight, fontSize: 12),
                ),
            ],
          ),
        ),
        // Relation badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            member.displayRelation,
            style: const TextStyle(
                color: _primaryGreen,
                fontSize: 12,
                fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  // ─── 4. Prayer Times (Dynamic from API) ──────────────────────────────────
  Widget _buildPrayerTimesSection(TrustModel trust) {
    final prayers = trust.prayerTimes;
    if (prayers.isEmpty) return const SizedBox.shrink();

    final multiTimePrayers = prayers.where((p) => !p.isSingleTime).toList();
    final singleTimePrayers = prayers.where((p) => p.isSingleTime).toList();

    // ── Header row builder ──
    Widget headerRow() => Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text('Prayer'.tr,
                      style: const TextStyle(
                          color: _textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Text('Azaan'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: _textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Text("Jama'at".tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: _textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Text('Akhiri Vakat'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: _textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
          ],
        );

    // ── Single prayer row (multi-time) ──
    Widget multiRow(p) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(p.title,
                    style: const TextStyle(
                        color: _textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text(p.azaan ?? '--',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: _textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text(p.jamaat ?? '--',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: _textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text(p.akhiri ?? '--',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: _textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );

    // ── Single prayer row (single-time) ──
    // Shows name + time, then '–' for Jamaat & Akhiri to stay aligned
    Widget singleRow(p) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(p.title,
                    style: const TextStyle(
                        color: _textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text(p.time ?? '--',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: _textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text('-',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: _textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text('-',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: _textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: _greyContainer, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PRAYER TIMES'.tr,
              style: const TextStyle(
                  color: _textDark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5)),
          const SizedBox(height: 10),
          headerRow(),
          const SizedBox(height: 4),
          ...multiTimePrayers.map(multiRow),
          ...singleTimePrayers.map(singleRow),
        ],
      ),
    );
  }

  // ─── 5. Trust Types + Membership Info ────────────────────────────────────
  Widget _buildTrustTypesAndMembership(TrustModel trust) {
    return Row(
      children: [
        // Trust Types chips
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: trust.trustTypes
                .map((type) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Text(type,
                          style: const TextStyle(
                              color: Color(0xFF1D4ED8),
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(width: 8),
        // Member No
        if (trust.membership.trustMemberNo != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Member No.'.tr,
                  style: const TextStyle(color: _textLight, fontSize: 10)),
              Text(
                trust.membership.trustMemberNo!,
                style: const TextStyle(
                    color: _textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // State Widgets
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator(color: _primaryGreen));
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mosque_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('No Trusts Found'.tr,
              style: const TextStyle(
                  color: _textDark, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('You have not joined any trust yet.'.tr,
              style: const TextStyle(color: _textLight, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 12),
          Text(_error ?? 'Error loading data'.tr,
              style: const TextStyle(color: _textDark),
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _fetchTrusts,
            icon: const Icon(Icons.refresh),
            label: Text('Retry'.tr),
            style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildCustomHeader(),
          Expanded(
            child: _loading
                ? _buildLoadingState()
                : _error != null
                    ? _buildErrorState()
                    : _trusts.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: _fetchTrusts,
                            color: _primaryGreen,
                            child: ListView.builder(
                              padding:
                                  const EdgeInsets.only(top: 8, bottom: 40),
                              itemCount: _trusts.length,
                              itemBuilder: (context, index) =>
                                  _buildTrustCard(_trusts[index]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
