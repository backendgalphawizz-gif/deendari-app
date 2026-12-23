import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
  title: 'Trust Agreement',
  intro:
      'Trust Admin,\nBy registering your Masjid, Madrasa, Dargah or trust on this platform and using the admin panel, you agree to the following terms:',
  points: [
    'Legal Registration (Legal Status): You guarantee that your organization is legally registered (e.g., under the Public Trust Act, Societies Act, or with the Waqf Board). You are responsible for providing accurate KYC and bank details for verification purposes.',
    'Accurate Information (Data Accuracy): The Trust Admin bears full responsibility for the accuracy of any data entered into the admin panel (such as prayer timings, announcements, banners, or member details). The app will not be responsible for any misunderstanding.',
    'Banner and Content Policy: You will not upload any text, photos, or banners that are political, promote hate, or are unverifiable. And if this happens then the responsibility will be of the trust admin. The App reserves the right to immediately remove such content.',
    'Tax and legal responsibility: It is your sole responsibility to ensure proper use of the funds collected, tax payments if applicable, and to provide receipts to donors and membership receipts. We are just a software provider.',
    'Direct and Split Payments: You know that any membership fees or donations received through this app will go directly to your verified bank account. The platform will automatically deduct its predetermined software commission or convenience fee, and the remaining funds will be transferred to the trust\'s bank account.',
    'Internal Disputes: If any member or payer has a complaint regarding payment or an issue concerning a refund, they must resolve it directly with the Trust. The app will not interfere in this.',
  ],
  declaration:
      'I am the authorized administrator of the organization and I have the right to take decisions. I have read and understood this agreement thoroughly.',
);

const _AgreementCopy _hindi = _AgreementCopy(
  title: 'ट्रस्ट एग्रीमेंट',
  intro:
      'मोहतरम हजरत,\nअपनी मस्जिद, मदरसा या ट्रस्ट को इस प्लेटफॉर्म पर रजिस्टर करने और एडमिन पैनल इस्तेमाल करने के लिए आप इन शर्तों से सहमत होते हैं:',
  points: [
    'कानूनी रजिस्ट्रेशन (लीगल स्टेटस): आप इस बात की गारंटी देते हैं कि आपका इदारा कानूनी तौर पर रजिस्टर्ड है (जैसे पब्लिक ट्रस्ट एक्ट, सोसाइटीज एक्ट, या वक्फ बोर्ड के तौर पर)। आप वेरिफिकेशन के लिए सही KYC और बैंक डिटेल्स देने के लिए ज़िम्मेदार हैं।',
    'सही मालूमात (डेटा सटीकता): एडमिन पैनल पर जो भी डेटा डाला जाएगा (जैसे नमाज़ का समय, कोई घोषणा, बैनर या सदस्यों की जानकारी), उसकी सही होने की पूरी ज़िम्मेदारी ट्रस्ट एडमिन की होगी। किसी भी ग़लतफ़हमी के लिए ऐप ज़िम्मेदार नहीं होगा।',
    'बैनर और कंटेंट पॉलिसी: आप कोई भी ऐसा टेक्स्ट, फोटो या बैनर अपलोड नहीं करेंगे जो सियासी (पॉलिटिकल) हो, नफ़रत फैलाता हो, या जिसका कोई पक्का सबूत न हो। और अगर ऐसा होता है तो इसकी ज़िम्मेदारी ट्रस्ट एडमिन की होगी। ऐप के पास ऐसी चीज़ों को तुरंत हटाने का हक है।',
    'टैक्स और कानूनी ज़िम्मेदारी: जमा किए गए पैसे का सही इस्तेमाल करना, जमा पैसे का अगर टैक्स हो, दानदाताओं को रसीद देना और सदस्यता रसीद पूरी तरह आपकी ज़िम्मेदारी है। हम सिर्फ एक सॉफ्टवेयर प्रोवाइडर हैं।',
    'डायरेक्ट और स्प्लिट पेमेंट: आप जानते हैं कि जो भी मेंबरशिप फीस या डोनेशन इस ऐप से आएगा, वह डायरेक्ट आपके वेरिफाइड बैंक अकाउंट में जाएगा। प्लेटफॉर्म अपना तयशुदा सॉफ्टवेयर कमीशन/कन्वीनियंस फीस वहां से ऑटो-डिडक्ट करके बाकी सारा पैसा ट्रस्ट के बैंक अकाउंट में ट्रांसफर होगा।',
    'आपास में मसले (विवाद): अगर किसी सदस्य या पेयर को पेमेंट को लेकर कोई शिकायत या रिफंड का मसला है, तो उसे ट्रस्ट को खुद सुलझाना होगा। ऐप इसमें कोई दखल नहीं देगा।',
  ],
  declaration:
      'मैं इदारे का अधिकृत एडमिन हूं और मुझे फैसला लेने का हक है। मैंने इस एग्रीमेंट को अच्छे से पढ़ और समझ लिया है।',
);

const _AgreementCopy _urdu = _AgreementCopy(
  title: 'ٹرسٹ معاہدہ',
  intro:
      'محترم حضرت،\nاپنی مسجد، مدرسہ یا ٹرسٹ کو اس پلیٹ فارم پر رجسٹر کرنے اور ایڈمن پینل استعمال کرنے کے لیے آپ ان شرائط سے اتفاق کرتے ہیں:',
  points: [
    'قانونی رجسٹریشن (لیگل سٹیٹس): آپ اس بات کی ضمانت دیتے ہیں کہ آپ کا ادارہ قانونی طور پر رجسٹرڈ ہے (مثلاً پبلک ٹرسٹ ایکٹ، سوسائٹیز ایکٹ، یا وقف بورڈ کے طور پر)۔ تصدیق کے لیے درست KYC اور بینک تفصیلات دینا آپ کی ذمہ داری ہے۔',
    'درست معلومات (ڈیٹا درستگی): ایڈمن پینل میں درج ہونے والا کوئی بھی ڈیٹا (نماز کے اوقات، اعلان، بینر یا اراکین کی معلومات) درست ہونے کی پوری ذمہ داری ٹرسٹ ایڈمن کی ہوگی۔ کسی بھی غلط فہمی کے لیے ایپ ذمہ دار نہیں ہوگی۔',
    'بینر اور مواد کی پالیسی: آپ ایسا متن، تصویر یا بینر اپ لوڈ نہیں کریں گے جو سیاسی ہو، نفرت پھیلائے، یا جس کا پختہ ثبوت نہ ہو۔ ایسا ہونے پر ذمہ داری ٹرسٹ ایڈمن کی ہوگی۔ ایپ کو ایسا مواد فوری طور پر ہٹانے کا حق حاصل ہے۔',
    'ٹیکس اور قانونی ذمہ داری: جمع شدہ رقم کا درست استعمال، قابلِ اطلاق ٹیکس، عطیہ دہندگان کو رسید دینا اور ممبرشپ رسید مکمل طور پر آپ کی ذمہ داری ہے۔ ہم صرف سافٹ ویئر فراہم کنندہ ہیں۔',
    'ڈائریکٹ اور اسپلٹ پیمنٹ: آپ جانتے ہیں کہ اس ایپ سے آنے والی ممبرشپ فیس یا عطیہ براہِ راست آپ کے تصدیق شدہ بینک اکاؤنٹ میں جائے گا۔ پلیٹ فارم اپنی مقررہ سافٹ ویئر کمیشن/کنوینینس فیس خود کاٹ کر باقی رقم ٹرسٹ کے بینک اکاؤنٹ میں منتقل کرے گا۔',
    'آپس کے تنازعات: اگر کسی رکن یا ادا کنندہ کو ادائیگی یا ریفنڈ سے متعلق شکایت ہو تو اسے ٹرسٹ خود حل کرے گا۔ ایپ اس میں مداخلت نہیں کرے گی۔',
  ],
  declaration:
      'میں ادارے کا مجاز ایڈمن ہوں اور مجھے فیصلہ کرنے کا حق ہے۔ میں نے یہ معاہدہ غور سے پڑھ اور سمجھ لیا ہے۔',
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

/// Shows the trust agreement. Returns `true` only when the user accepts.
Future<bool> showTrustAgreement() async {
  final agreed = await Get.dialog<bool>(
    const TrustAgreementDialog(),
    barrierDismissible: false,
  );
  return agreed == true;
}

class TrustAgreementDialog extends StatefulWidget {
  const TrustAgreementDialog({super.key});

  @override
  State<TrustAgreementDialog> createState() => _TrustAgreementDialogState();
}

class _TrustAgreementDialogState extends State<TrustAgreementDialog> {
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
                        'Cancel'.tr,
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
                        'Proceed to Register'.tr,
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
