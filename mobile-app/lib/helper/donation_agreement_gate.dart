import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/model/mosque_model.dart';
import '../util/shard_prefrences.dart';
import '../view/screens/nearby_mosque/donation_payment_screen.dart';

const Color _kGreen = Color(0xFF065B24);

class _AgreementCopy {
  final String title;
  final String intro;
  final List<String> points;
  final String declaration;

  const _AgreementCopy({
    required this.title,
    required this.intro,
    required this.points,
    required this.declaration,
  });
}

const _AgreementCopy _english = _AgreementCopy(
  title: 'User Agreement & Disclaimer',
  intro:
      'By proceeding with this payment (Donation or Membership), you explicitly read, understand, and agree to the following terms and conditions:',
  points: [
    'Technical Platform (Aggregator): This application operates solely as a technical aggregator. It helps you discover local Masjids, Madrasas, and Trusts in your vicinity and connects you directly to their respective payment systems.',
    'Direct Bank Transfer: 100% of your membership fees or donations are transferred directly into the verified bank account of the selected institution (Idara). This application does not store, escrow, or hold your funds in its corporate account at any point. Our platform only charges a nominal software fee/commission directly to the institution.',
    'Verified Institutions: We follow a strict verification process. A Masjid, Madrasa, or Trust is only onboarded after thorough vetting of their registration documents and official bank credentials. While we perform diligent background checks for your peace of mind, you are encouraged to independently verify the institution\'s credentials before making a payment.',
    'Non-Refundable Payments: All transactions completed through this application are final and strictly non-refundable. For any transaction-related queries, disputes, or to claim tax-exemption receipts (such as 80G), you must contact the respective institution directly.',
    'Utilization of Funds: This application holds no responsibility, oversight, or role in how the administrators of the institution manage, allocate, or utilize the received funds.',
  ],
  declaration:
      'I hereby confirm that I have read and understood all the terms, conditions, and disclaimers stated above. I acknowledge that this application functions strictly as a software intermediary.',
);

const _AgreementCopy _hindi = _AgreementCopy(
  title: 'यूज़र एग्रीमेंट',
  intro:
      'पेमेंट (डोनेशन या मेंबरशिप) के साथ आगे बढ़ने से पहले, आप इन बातों से सहमत होते हैं:',
  points: [
    'टेक्निकल प्लेटफॉर्म: यह एप्लीकेशन सिर्फ एक ज़रिया (एग्रीगेटर) है जो आपको आपके आस-पास की मस्जिदों, मदरसों और ट्रस्टों को ढूंढने में मदद करता है और आपको उनके पेमेंट सिस्टम से जोड़ता है।',
    'डायरेक्ट बैंक ट्रांसफर: आपकी मेंबरशिप फीस या डोनेशन का 100% पैसा डायरेक्ट उस इदारे (संस्था) के वेरिफाइड बैंक अकाउंट में चला जाता है। हमारा प्लेटफॉर्म सिर्फ इदारे से एक छोटा सा सॉफ्टवेयर शुल्क/कमीशन लेता है। यह एप्लीकेशन आपके भेजे गए पैसे को कोई भी वक्त अपनी कंपनी अकाउंट में जमा या होल्ड नहीं करता है।',
    'तस्दीक शुदा इदारे (सत्यापित प्लेटफ़ॉर्म): हम एक सख्त सत्यापन प्रक्रिया का पालन करते हैं और किसी भी मस्जिद, मदरसा या ट्रस्ट को ऐप पर तभी रजिस्टर करते हैं जब उनके ज़रूरी दस्तावेज़ और आधिकारिक बैंक विवरण सही पाए जाते हैं। आपकी तसल्ली के लिए हम पूरी तरह चेकिंग करते हैं, फिर भी अगर आप चाहें तो अपनी तसल्ली के लिए खुद भी उनके डॉक्यूमेंट्स चेक करके बेहिचक पेमेंट कर सकते हैं।',
    'गैर-वापसी योग्य भुगतान: इस ऐप के ज़रिए किया गया कोई भी भुगतान अंतिम है और इसे वापस (रिफंड) नहीं किया जा सकता। अगर कोई सवाल या दिक्कत हो, या कर छूट रसीद (जैसे 80G) चाहिए हो, तो आपको सीधे उस इदारे से संपर्क करना होगा।',
    'पैसे का इस्तेमाल: इदारे के एडमिन उस पैसे को कैसे खर्च या इस्तेमाल करते हैं, इसमें इस एप्लीकेशन की कोई ज़िम्मेदारी या रोल नहीं होता।',
  ],
  declaration:
      'मैंने सारी शर्तें और डिस्क्लेमर को अच्छे से पढ़ और समझ लिया है। मैं मानता/मानती हूं कि ये ऐप सिर्फ एक सॉफ्टवेयर ज़रिया है।',
);

const _AgreementCopy _urdu = _AgreementCopy(
  title: 'یوزر معاہدہ اور ڈس کلیمر',
  intro:
      'اس ادائیگی (عطیہ یا ممبرشپ) کے ساتھ آگے بڑھنے سے پہلے، آپ درج ذیل باتوں سے اتفاق کرتے ہیں:',
  points: [
    'تکنیکی پلیٹ فارم (ایگریگیٹر): یہ ایپلیکیشن صرف ایک تکنیکی ذریعہ (ایگریگیٹر) ہے جو آپ کو قریبی مساجد، مدارس اور ٹرسٹ تلاش کرنے میں مدد دیتی ہے اور آپ کو ان کے ادائیگی کے نظام سے جوڑتی ہے۔',
    'براہِ راست بینک ٹرانسفر: آپ کی ممبرشپ فیس یا عطیہ کا 100% رقم براہِ راست منتخب ادارے کے تصدیق شدہ بینک اکاؤنٹ میں جاتی ہے۔ یہ ایپلیکیشن کسی بھی وقت آپ کی رقم اپنی کمپنی اکاؤنٹ میں جمع یا ہولڈ نہیں کرتی۔ ہمارا پلیٹ فارم ادارے سے صرف ایک معمولی سافٹ ویئر فیس/کمیشن لیتا ہے۔',
    'تصدیق شدہ ادارے: ہم سخت تصدیقی عمل کی پیروی کرتے ہیں اور کسی بھی مسجد، مدرسہ یا ٹرسٹ کو ایپ پر تبھی رجسٹر کرتے ہیں جب ان کے ضروری دستاویزات اور سرکاری بینک تفصیلات درست ثابت ہوں۔ آپ کی اطمینان کے لیے ہم مکمل چیکنگ کرتے ہیں، پھر بھی آپ چاہیں تو خود بھی ان کے دستاویزات چیک کر کے ادائیگی کر سکتے ہیں۔',
    'غیر واپسی ادائیگیاں: اس ایپ کے ذریعے مکمل ہونے والی تمام ادائیگیاں حتمی ہیں اور واپس (ریفنڈ) نہیں کی جا سکتیں۔ کسی بھی لین دین سے متعلق سوال، تنازع، یا ٹیکس چھوٹ کی رسید (جیسے 80G) کے لیے براہِ راست متعلقہ ادارے سے رابطہ کریں۔',
    'رقم کا استعمال: ادارے کے ایڈمن اس رقم کو کیسے خرچ یا استعمال کرتے ہیں، اس میں اس ایپلیکیشن کی کوئی ذمہ داری یا کردار نہیں ہے۔',
  ],
  declaration:
      'میں تصدیق کرتا/کرتی ہوں کہ میں نے اوپر بیان کردہ تمام شرائط، حالات اور ڈس کلیمر غور سے پڑھ اور سمجھ لیے ہیں۔ میں تسلیم کرتا/کرتی ہوں کہ یہ ایپ صرف ایک سافٹ ویئر ذریعہ ہے۔',
);

_AgreementCopy _copyForLocale() {
  switch (Get.locale?.languageCode) {
    case 'hi':
      return _hindi;
    case 'ur':
      return _urdu;
    default:
      return _english;
  }
}

String _agreementStorageKey() {
  final rawId = SharedPre.getValue(SharedPre.userId);
  final userId = (rawId ?? '').toString().trim();
  return 'donation_agreement_done_${userId.isEmpty ? 'guest' : userId}';
}

/// Opens the user agreement once per logged-in user, then the donation screen.
///
/// Agree continues to donation. Skip closes the popup and does not open
/// donation this time. Either choice is saved for that user, so the popup
/// does not appear again.
Future<void> openMosqueDonation(MosqueModel mosque) async {
  final storageKey = _agreementStorageKey();
  final alreadyDone = await SharedPre.getBoolValue(storageKey);
  if (!alreadyDone) {
    final agreed = await Get.dialog<bool>(
      const DonationAgreementDialog(),
      barrierDismissible: false,
    );
    if (agreed == null) return;
    await SharedPre.setValue(storageKey, true);
    if (!agreed) return;
  }
  Get.to(() => DonationPaymentScreen(mosque: mosque));
}

class DonationAgreementDialog extends StatefulWidget {
  const DonationAgreementDialog({super.key});

  @override
  State<DonationAgreementDialog> createState() =>
      _DonationAgreementDialogState();
}

class _DonationAgreementDialogState extends State<DonationAgreementDialog> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final copy = _copyForLocale();
    final isRtl = Get.locale?.languageCode == 'ur';

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 460,
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                decoration: const BoxDecoration(
                  color: _kGreen,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Text(
                  copy.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        copy.intro,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: Color(0xFF243028),
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final point in copy.points) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Icon(Icons.circle, size: 7, color: _kGreen),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                point,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.45,
                                  color: Color(0xFF243028),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                      Text(
                        copy.declaration,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF243028),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 12, 8),
                child: CheckboxListTile(
                  value: _accepted,
                  activeColor: _kGreen,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    'I have read and understood this agreement.'.tr,
                    style: const TextStyle(fontSize: 13.5, height: 1.3),
                  ),
                  onChanged: (value) {
                    setState(() => _accepted = value ?? false);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Get.back(result: false),
                      child: Text(
                        'Skip'.tr,
                        style: const TextStyle(
                          color: Color(0xFF667085),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed:
                          _accepted ? () => Get.back(result: true) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kGreen,
                        disabledBackgroundColor: const Color(0xFFD5DDD8),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Agree and Donate'.tr,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
