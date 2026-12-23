import 'dart:convert';
import 'package:deenverse/services/cashfree_payment_service.dart';
import 'package:deenverse/view/primartbutton/primary_button.dart';
import 'package:dio/dio.dart' show Options;
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../../helper/auth_interceptor.dart';
import '../../../helper/auth_service.dart';
import '../../../util/shard_prefrences.dart';
import '../../../util/app_constants.dart';
import '../../../data/model/mosque_model.dart';
import 'donation_success_screen.dart';
import '../../base/custom_snackbar.dart';

class DonationPaymentScreen extends StatefulWidget {
  final MosqueModel mosque;
  final String amount;

  const DonationPaymentScreen(
      {super.key, required this.mosque, this.amount = ""});

  @override
  State<DonationPaymentScreen> createState() => _DonationPaymentScreenState();
}

class _DonationPaymentScreenState extends State<DonationPaymentScreen> {
  String? _selectedCategoryId;
  String _paymentMethod = 'Cashfree';
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _otherCategoryController =
      TextEditingController();

  List<Map<String, String>> categories = [];
  bool _isLoadingCategories = true;
  bool _paymentInProgress = false;
  int? _cashfreeMethodId;
  String? _cashfreeMode;
  Future<void>? _gatewayLoad;

  @override
  void initState() {
    super.initState();
    if (widget.amount.isNotEmpty) {
      _amountController.text = widget.amount;
    }
    _fetchCategories();
    _gatewayLoad = _loadCashfreeGateway();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _otherCategoryController.dispose();
    super.dispose();
  }

  List<String> _allowedMosqueDonationTypes() {
    if (widget.mosque.donationCategoryNames.isNotEmpty) {
      return widget.mosque.donationCategoryNames;
    }
    if (widget.mosque.donationTypes.isNotEmpty) {
      return widget.mosque.donationTypes;
    }
    return const [];
  }

  bool _isOthersName(String? name) {
    final lower = name?.trim().toLowerCase() ?? '';
    return lower == 'others' ||
        lower == 'other' ||
        lower == 'अन्य' ||
        lower == 'دیگر';
  }

  bool _matchesDonationTypeName(String categoryName, String allowedName) {
    String norm(String value) =>
        value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final category = norm(categoryName);
    final allowed = norm(allowedName);
    if (category == allowed) return true;
    if (_isOthersName(category) && _isOthersName(allowed)) return true;
    if ((category == 'sadqa' || category == 'sadka') &&
        (allowed == 'sadqa' || allowed == 'sadka')) {
      return true;
    }
    return false;
  }

  List<Map<String, String>> _filterCategoriesForMosque(
    List<Map<String, String>> allCategories,
    List<String> allowedTypes,
  ) {
    if (allowedTypes.isEmpty) return allCategories;

    final filtered = <Map<String, String>>[];
    for (final allowed in allowedTypes) {
      final match = allCategories.firstWhere(
        (cat) => _matchesDonationTypeName(cat['name'] ?? '', allowed),
        orElse: () => <String, String>{},
      );
      if (match.isNotEmpty &&
          !filtered.any((item) => item['id'] == match['id'])) {
        filtered.add(match);
      }
    }
    return filtered;
  }

  List<Map<String, String>> _defaultCategories() {
    return [
      {"id": "1", "name": "Zakat"},
      {"id": "2", "name": "Sadqa"},
      {"id": "3", "name": "Imdad Committee"},
      {"id": "4", "name": "Others"},
    ];
  }

  void _applyCategoryList(List<Map<String, String>> fetchedCategories) {
    final allowedTypes = _allowedMosqueDonationTypes();
    var nextCategories = fetchedCategories.isNotEmpty
        ? fetchedCategories
        : _defaultCategories();

    if (allowedTypes.isNotEmpty) {
      nextCategories = _filterCategoriesForMosque(nextCategories, allowedTypes);
    }

    final allowsOthers =
        allowedTypes.any((type) => _isOthersName(type)) || allowedTypes.isEmpty;
    if (allowsOthers &&
        !nextCategories.any((cat) => _isOthersName(cat['name']))) {
      final othersFromAll = fetchedCategories.firstWhere(
        (cat) => _isOthersName(cat['name']),
        orElse: () => <String, String>{},
      );
      nextCategories.add(
        othersFromAll.isNotEmpty
            ? othersFromAll
            : {"id": "other", "name": "Others"},
      );
    }

    categories = nextCategories;
    _selectedCategoryId =
        categories.isNotEmpty ? categories.first['id'] : null;
    _isLoadingCategories = false;
  }

  Future<void> _loadCashfreeGateway() async {
    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) return;
      final dio = DioFactory.create();
      final response = await dio.get(
        '${AppConstants.BASE_URL}${AppConstants.PAYMENT_METHODS}',
        options: Options(headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        }),
      );
      final list = _paymentMethodList(response.data);
      Map? cashfree;
      if (list != null) {
        for (final item in list) {
          if (item is! Map) continue;
          final label = _methodLabel(item);
          if (label.contains('cashfree')) cashfree = item;
        }
      }
      if (!mounted) return;
      final gateway = cashfree;
      if (gateway == null) {
        debugPrint('Cashfree gateway not listed in payment-methods');
        return;
      }
      final methodId = int.tryParse('${gateway['id']}');
      final mode = _methodValue(gateway, const [
        'payment_mode',
        'mode',
        'environment',
      ]);
      setState(() {
        _cashfreeMethodId = methodId;
        _cashfreeMode = mode;
      });
      debugPrint(
          'Cashfree gateway id=$_cashfreeMethodId mode=$_cashfreeMode');
    } catch (e) {
      debugPrint('Cashfree gateway lookup failed: $e');
    }
  }

  List<dynamic>? _paymentMethodList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is! Map) return null;
    for (final key in const ['data', 'payment_methods', 'methods']) {
      final found = _paymentMethodList(raw[key]);
      if (found != null) return found;
    }
    return null;
  }

  String _methodLabel(Map item) {
    final parts = [
      item['type'],
      item['payment_type'],
      item['gateway'],
      item['method'],
      item['slug'],
      item['name'],
      item['title'],
    ];
    return parts
        .where((part) => part != null)
        .map((part) => part.toString().toLowerCase().replaceAll(RegExp(r'[^a-z]'), ''))
        .join(' ');
  }

  String? _methodValue(Map item, List<String> keys) {
    for (final key in keys) {
      final value = item[key]?.toString().trim() ?? '';
      if (value.isNotEmpty && value != 'null') return value;
    }
    return null;
  }

  Future<void> _fetchCategories() async {
    try {
      String token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) {
        debugPrint('Auth token missing, aborting categories fetch');
        setState(() => _isLoadingCategories = false);
        return;
      }

      var dio = DioFactory.create();
      var response = await dio.get(
        '${AppConstants.BASE_URL}${AppConstants.DONATION_Category}',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      debugPrint("Categories response: ${response.data}");

      if (response.statusCode == 200 && response.data['result'] == true) {
        List<dynamic> data = response.data['data'];
        final fetchedCategories = data
            .map((e) =>
                {"id": e["id"].toString(), "name": e["name"].toString()})
            .cast<Map<String, String>>()
            .toList();

        setState(() => _applyCategoryList(fetchedCategories));
      } else {
        debugPrint("Categories fetch failed: ${response.data}");
        setState(() => _isLoadingCategories = false);
      }
    } catch (e) {
      debugPrint("Error fetching categories: $e");
      setState(() => _isLoadingCategories = false);
    }
  }

  bool _isOtherCategorySelected() {
    if (_selectedCategoryId == null || categories.isEmpty) return false;
    // Match by id first
    final selected = categories.firstWhere(
      (cat) => cat["id"] == _selectedCategoryId,
      orElse: () => <String, String>{},
    );
    if (selected.isEmpty) return false;
    final name = selected["name"]?.toLowerCase().trim() ?? '';
    // Treat as "other" if id is literally "other" OR name contains "other"
    return name == 'others' ||
        name == 'other' ||
        _selectedCategoryId == 'other';
  }

  Future<void> _recordVerifiedDonation({
    required String token,
    required String transactionId,
    required String orderId,
    String? cfPaymentId,
  }) async {
    String categoryId = _selectedCategoryId ?? '1';
    if (_isOtherCategorySelected()) {
      final found = categories.firstWhere(
        (cat) =>
            cat["name"]?.toLowerCase() == "others" &&
            cat["id"] != null &&
            cat["id"] != 'other',
        orElse: () => <String, String>{},
      );
      if (found.isNotEmpty && found["id"] != null) {
        categoryId = found["id"]!;
      }
    }

    final bool isOther = _isOtherCategorySelected();
    final String otherText =
        isOther ? _otherCategoryController.text.trim() : '';

    debugPrint(
        'Donation payload → category_id=$categoryId, other_category=$otherText');

    try {
      final uri =
          Uri.parse('${AppConstants.BASE_URL}${AppConstants.DONATION_STORE}');
      final request = http.MultipartRequest('POST', uri);

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      request.fields['category_id'] = categoryId;
      request.fields['amount'] = _amountController.text.trim();
      request.fields['description'] = _descriptionController.text.trim();
      request.fields['trust_id'] = widget.mosque.id.toString();
      request.fields['mosque_id'] = widget.mosque.id.toString();
      if (transactionId.isNotEmpty) {
        request.fields['transaction_id'] = transactionId;
      }
      if (cfPaymentId != null && cfPaymentId.isNotEmpty) {
        request.fields['cf_payment_id'] = cfPaymentId;
      }
      request.fields['order_id'] = orderId;
      request.fields['payment_method'] = 'cashfree';
      request.fields['payment_status'] = 'success';

      if (isOther && otherText.isNotEmpty) {
        request.fields['other_category'] = otherText;
      }

      final streamed = await request.send();
      final body = await streamed.stream.bytesToString();
      debugPrint('donation-store response: ${streamed.statusCode} $body');

      if (streamed.statusCode == 401 || streamed.statusCode == 403) {
        AuthService.handleUnauthorized();
        return;
      }

      if (streamed.statusCode == 200) {
        final decoded = jsonDecode(body);
        final bool success =
            (decoded['status'] == true) || (decoded['result'] == true);

        if (success) {
          final String currentDate =
              DateFormat('MMM dd, yyyy • hh:mm a').format(DateTime.now());
          final String amt = _amountController.text.trim();

          final int donationId =
              (decoded['data']?['donation']?['id'] as num?)?.toInt() ??
                  (decoded['data']?['id'] as num?)?.toInt() ??
                  0;

          String categoryName = '';
          try {
            if (isOther && otherText.isNotEmpty) {
              categoryName = otherText;
            } else {
              final matched = categories.firstWhere(
                  (c) => c['id']?.toString() == categoryId,
                  orElse: () => <String, String>{});
              if (matched.isNotEmpty) categoryName = matched['name'] ?? '';
            }
          } catch (_) {}

          Get.to(() => DonationSuccessScreen(
                amount: amt,
                trustName: widget.mosque.name,
                transactionId:
                    transactionId.isEmpty ? '—' : transactionId,
                paymentMethod: _paymentMethod,
                date: currentDate,
                categoryName: categoryName,
                donationId: donationId,
              ));
        } else {
          final msg =
              decoded['message']?.toString() ?? 'Failed to record donation'.tr;
          showCustomSnackBarWithTitle("Error".tr, msg);
        }
      } else {
        showCustomSnackBarWithTitle("Error".tr, "Failed to record donation".tr);
      }
    } catch (e) {
      debugPrint("Error saving donation: $e");
      showCustomSnackBarWithTitle(
          "Error".tr, "Failed to save donation status".tr);
    } finally {
      if (mounted) setState(() => _paymentInProgress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          _buildCustomHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrgInfoCard(),
                  const SizedBox(height: 20),
                  Text("Select Donation Category".tr,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor)),
                  const SizedBox(height: 10),
                  _buildDropdown(),
                  if (_isOtherCategorySelected()) ...[
                    const SizedBox(height: 10),
                    _buildOtherCategoryField(),
                  ],
                  const SizedBox(height: 20),
                  Text("enter_amount".tr,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor)),
                  const SizedBox(height: 10),
                  _buildAmountField(),
                  const SizedBox(height: 10),
                  Text("Description (Optional)".tr,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor)),
                  const SizedBox(height: 10),
                  _buildDescriptionField(),
                  const SizedBox(height: 10),
                  // const SizedBox(height: 20),
                  // Text("Select Payment Method".tr,
                  //     style: TextStyle(
                  //         fontSize: 16,
                  //         fontWeight: FontWeight.bold,
                  //         color: textColor)),
                  // const SizedBox(height: 10),
                  // _buildRadioOption(
                  //     "Razor Pay".tr, Icons.credit_card, "Razor Pay"),
                  // const SizedBox(height: 30),
                  // _buildSecurityBadge(),
                  const SizedBox(height: 30),
                  PrimaryBtn(
                    title: "Donate Now".tr,
                    isLoading: _paymentInProgress,
                    onPressed: _paymentInProgress ? () {} : _handlePayment,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomHeader() {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/icon/appbarbackground.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                onPressed: () => Get.back(),
              ),
            ),
            Text(
              "Donation".tr,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrgInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          // Dynamic mosque image or fallback icon
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 60,
              height: 60,
              color: Colors.grey[200],
              child: widget.mosque.imageUrl != null &&
                      widget.mosque.imageUrl.toString().isNotEmpty
                  ? Image.network(
                      widget.mosque.imageUrl.toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.mosque,
                        color: Theme.of(context).primaryColor,
                        size: 40,
                      ),
                    )
                  : Icon(
                      Icons.mosque,
                      color: Theme.of(context).primaryColor,
                      size: 40,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.mosque.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: null,
                  ),
                ),
                Text(
                  "${widget.mosque.address ?? ""}",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FIX: Dynamic dropdown with proper loading state and error handling
  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: _isLoadingCategories
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text("".tr),
                ],
              ),
            )
          : categories.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    "No categories available".tr,
                    style: const TextStyle(color: Colors.grey),
                  ),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategoryId,
                    isExpanded: true,
                    hint: Text("Select Category".tr),
                    items: categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat["id"],
                        child: Text(cat["name"] ?? ''),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() => _selectedCategoryId = newValue);
                    },
                  ),
                ),
    );
  }

  Widget _buildOtherCategoryField() {
    return TextField(
      controller: _otherCategoryController,
      onChanged: (value) => setState(() {}),
      decoration: InputDecoration(
        labelText: "Other category".tr,
        hintText: "Enter category".tr,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1B5E20)),
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return TextField(
      controller: _amountController,
      keyboardType: TextInputType.number,
      onChanged: (val) => setState(() {}),
      decoration: InputDecoration(
        prefixText: "₹ ",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1B5E20)),
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return TextField(
      controller: _descriptionController,
      keyboardType: TextInputType.text,
      onChanged: (val) => setState(() {}),
      decoration: InputDecoration(
        prefixText: "",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1B5E20)),
        ),
      ),
    );
  }

  Widget _buildRadioOption(String title, IconData icon, String value) {
    bool isSelected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.grey.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey),
            const SizedBox(width: 12),
            Text(title.tr,
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color)),
            const Spacer(),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: Theme.of(context).primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityBadge() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified_user_outlined,
              color: Theme.of(context).primaryColor),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Your contribution is secured.".tr,
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodyLarge?.color)),
              Text("Trusted by 10k+ donors.".tr,
                  style: TextStyle(
                      fontSize: 12, color: Theme.of(context).hintColor)),
            ],
          ),
        ],
      ),
    );
  }

  double? _parseAmount(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[^\d.]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  Future<void> _handlePayment() async {
    final amount = _parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      showCustomSnackBarWithTitle("Error".tr, "Please enter a valid amount".tr);
      return;
    }
    final payAmount = CashfreeCreateOrderRequest.normalizeAmount(amount);
    if (payAmount <= 0) {
      showCustomSnackBarWithTitle("Error".tr, "Please enter a valid amount".tr);
      return;
    }

    if (_selectedCategoryId == null) {
      showCustomSnackBarWithTitle(
          "Error".tr, "Please select a donation category".tr);
      return;
    }

    if (_isOtherCategorySelected() &&
        _otherCategoryController.text.trim().isEmpty) {
      showCustomSnackBarWithTitle("Error".tr, "Please enter other category".tr);
      return;
    }

    if (_paymentInProgress) return;
    setState(() => _paymentInProgress = true);

    final token = await SharedPre.getStringValue(SharedPre.userToken);
    if (token.isEmpty) {
      showCustomSnackBarWithTitle('Auth Error'.tr, 'User token not found'.tr);
      if (mounted) setState(() => _paymentInProgress = false);
      return;
    }

    try {
      await _gatewayLoad;
      final mosqueId = int.tryParse(widget.mosque.id.toString());
      final result = await CashfreePaymentService.instance.pay(
        token: token,
        scopeKey: 'category_donation:${widget.mosque.id}:$payAmount',
        request: CashfreeCreateOrderRequest(
          purpose: CashfreePurpose.categoryDonation,
          amount: payAmount,
          trustId: mosqueId,
          mosqueId: mosqueId,
          paymentMethodId: _cashfreeMethodId,
          paymentMode: _cashfreeMode,
          categoryId: int.tryParse(_selectedCategoryId ?? ''),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : 'Donation to ${widget.mosque.name}',
          remarks: _descriptionController.text.trim(),
          otherCategory: _isOtherCategorySelected()
              ? _otherCategoryController.text.trim()
              : null,
        ),
      );
      if (!mounted) return;
      if (result.unauthorized) {
        AuthService.handleUnauthorized();
        return;
      }
      if (!result.isPaid) {
        showCustomSnackBar(result.message ?? 'Payment Failed'.tr, isError: true);
        return;
      }
      await _recordVerifiedDonation(
        token: token,
        transactionId: result.transactionId ?? '',
        orderId: result.orderId ?? '',
        cfPaymentId: result.cfPaymentId,
      );
    } catch (e) {
      debugPrint('Cashfree donation error: $e');
      showCustomSnackBar('Payment Failed'.tr, isError: true);
    } finally {
      if (mounted) setState(() => _paymentInProgress = false);
    }
  }
}
