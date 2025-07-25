import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TermsAndConditionsPage extends StatefulWidget {
  const TermsAndConditionsPage({super.key});

  @override
  TermsAndConditionsPageState createState() => TermsAndConditionsPageState();
}

class TermsAndConditionsPageState extends State<TermsAndConditionsPage> {
  bool _isAccepted = false;
  final ScrollController _scrollController = ScrollController();
  bool _hasScrolledToBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      if (!_hasScrolledToBottom) {
        setState(() {
          _hasScrolledToBottom = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الشروط والأحكام'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [IconButton(icon: Icon(Icons.share), onPressed: _shareTerms)],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  SizedBox(height: 24),
                  _buildLastUpdated(),
                  SizedBox(height: 24),
                  _buildTermsContent(),
                  SizedBox(height: 100), // مساحة إضافية للتمرير
                ],
              ),
            ),
          ),
          _buildAcceptanceSection(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[600]!, Colors.blue[800]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.gavel, size: 48, color: Colors.white),
          SizedBox(height: 16),
          Text(
            'شروط وأحكام الاستخدام',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'يرجى قراءة الشروط والأحكام بعناية قبل استخدام التطبيق',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLastUpdated() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.amber[700], size: 20),
          SizedBox(width: 8),
          Text(
            'آخر تحديث: 15 يوليو 2025',
            style: TextStyle(
              color: Colors.amber[700],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection(
          '1. مقدمة',
          'مرحباً بك في تطبيق المهام. هذه الشروط والأحكام تحكم استخدامك للتطبيق والخدمات المقدمة. باستخدام التطبيق، أنت توافق على الالتزام بهذه الشروط.',
        ),

        _buildSection(
          '2. قبول الشروط',
          'بتحميل واستخدام التطبيق، أنت تؤكد أنك:\n• بلغت سن الرشد القانوني في بلدك\n• قرأت وفهمت هذه الشروط\n• توافق على الالتزام بجميع الشروط والأحكام\n• تتحمل المسؤولية الكاملة عن استخدامك للتطبيق',
        ),

        _buildSection(
          '3. وصف الخدمة',
          'تطبيق المهام يوفر لك:\n• إنشاء وإدارة المهام والملاحظات\n• تنظيم المهام في فئات مختلفة\n• إعداد تذكيرات وإشعارات\n• مزامنة البيانات عبر الأجهزة\n• إحصائيات وتقارير عن الإنجازات',
        ),

        _buildSection(
          '4. الاستخدام المقبول',
          'يُحظر عليك استخدام التطبيق في:\n• أي أنشطة غير قانونية أو مضرة\n• انتهاك حقوق الملكية الفكرية\n• نشر محتوى مسيء أو مضلل\n• محاولة اختراق أو إلحاق الضرر بالتطبيق\n• مشاركة معلومات الحساب مع الآخرين',
        ),

        _buildSection(
          '5. حسابك ومسؤولياتك',
          'أنت مسؤول عن:\n• الحفاظ على سرية بيانات حسابك\n• جميع الأنشطة التي تتم تحت حسابك\n• إبلاغنا فوراً عن أي استخدام غير مصرح به\n• تحديث معلوماتك الشخصية\n• إنشاء نسخ احتياطية من بياناتك المهمة',
        ),

        _buildSection(
          '6. الخصوصية وحماية البيانات',
          'نحن نلتزم بحماية خصوصيتك:\n• نجمع فقط البيانات الضرورية لتشغيل التطبيق\n• لا نشارك معلوماتك مع أطراف ثالثة دون إذنك\n• نستخدم تقنيات التشفير لحماية بياناتك\n• يمكنك طلب حذف حسابك وبياناتك في أي وقت\n• راجع سياسة الخصوصية للمزيد من التفاصيل',
        ),

        _buildSection(
          '7. الملكية الفكرية',
          'جميع الحقوق محفوظة:\n• التطبيق والمحتوى مملوك لشركتنا\n• لا يحق لك نسخ أو تعديل أو توزيع التطبيق\n• العلامات التجارية والشعارات مملوكة لنا\n• المحتوى الذي تنشئه يبقى ملكاً لك\n• نحتفظ بالحق في استخدام الإحصائيات المجهولة',
        ),

        _buildSection(
          '8. توفر الخدمة',
          'نسعى لتوفير خدمة مستقرة ولكن:\n• قد تحدث انقطاعات مؤقتة للصيانة\n• لا نضمن عدم حدوث أخطاء أو مشاكل تقنية\n• قد نوقف الخدمة مؤقتاً لأسباب تقنية\n• سنبذل قصارى جهدنا لإصلاح المشاكل سريعاً\n• يمكنك الإبلاغ عن المشاكل عبر قسم الدعم',
        ),

        _buildSection(
          '9. الدفع والاشتراكات',
          'بخصوص الخدمات المدفوعة:\n• الأسعار قابلة للتغيير بإشعار مسبق\n• الدفع مطلوب مقدماً للخدمات المدفوعة\n• لا نسترد الرسوم إلا في حالات استثنائية\n• يمكنك إلغاء الاشتراك في أي وقت\n• ستحتفظ بالوصول حتى انتهاء فترة الاشتراك',
        ),

        _buildSection(
          '10. إنهاء الحساب',
          'يمكن إنهاء حسابك في الحالات التالية:\n• انتهاك الشروط والأحكام\n• استخدام التطبيق لأغراض غير قانونية\n• عدم الدفع للخدمات المدفوعة\n• طلبك لحذف الحساب\n• إغلاق التطبيق نهائياً (مع إشعار مسبق)',
        ),

        _buildSection(
          '11. إخلاء المسؤولية',
          'استخدام التطبيق على مسؤوليتك الخاصة:\n• لا نضمن دقة أو اكتمال المعلومات\n• لا نتحمل مسؤولية أي خسائر أو أضرار\n• التطبيق يُقدم "كما هو" دون ضمانات\n• أنت مسؤول عن نسخ بياناتك احتياطياً\n• لا نضمن التوافق مع جميع الأجهزة',
        ),

        _buildSection(
          '12. التغييرات على الشروط',
          'نحتفظ بالحق في تعديل الشروط:\n• سيتم إشعارك بالتغييرات قبل سريانها\n• استمرار الاستخدام يعني موافقتك على التغييرات\n• يمكنك رفض التغييرات وإنهاء حسابك\n• التحديثات الجوهرية تتطلب موافقتك الصريحة\n• راجع الشروط بانتظام للاطلاع على التحديثات',
        ),

        _buildSection(
          '13. القانون الحاكم',
          'هذه الشروط تخضع لـ:\n• قوانين المملكة المغربية\n• الاختصاص القضائي للمحاكم المغربية\n• في حالة التضارب، النص العربي هو المرجع\n• أي نزاع يُحل عبر التحكيم أولاً\n• نسعى لحل النزاعات ودياً قبل اللجوء للقضاء',
        ),

        _buildSection(
          '14. معلومات الاتصال',
          'للاستفسارات والدعم:\n• البريد الإلكتروني: support@tasksapp.com\n• الهاتف: +212 6 12 34 56 78\n• العنوان:تيط مليل، المملكة المغربية\n• ساعات العمل: الاثنين - الجمعة (9 ص - 5 م)\n• الموقع الإلكتروني: www.tasksapp.com',
        ),
      ],
    );
  }

  Widget _buildSection(String title, String content) {
    return Container(
      margin: EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[700],
            ),
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcceptanceSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          CheckboxListTile(
            title: Text(
              'أوافق على الشروط والأحكام',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'يجب الموافقة على الشروط لاستخدام التطبيق',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            value: _isAccepted,
            onChanged: _hasScrolledToBottom
                ? (value) {
                    setState(() {
                      _isAccepted = value ?? false;
                    });
                  }
                : null,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: Colors.blue[600],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red[600],
                    side: BorderSide(color: Colors.red[600]!),
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('رفض'),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isAccepted
                      ? () => Navigator.pop(context, true)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('موافق'),
                ),
              ),
            ],
          ),
          if (!_hasScrolledToBottom)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'يرجى التمرير لأسفل لقراءة جميع الشروط',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _shareTerms() {
    // مشاركة رابط الشروط والأحكام
    Clipboard.setData(
      ClipboardData(text: 'شروط وأحكام تطبيق المهام: www.tasksapp.com/terms'),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم نسخ الرابط'), backgroundColor: Colors.green),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

// صفحة منفصلة لسياسة الخصوصية
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('سياسة الخصوصية'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPrivacyHeader(),
            SizedBox(height: 24),
            _buildPrivacySection(
              'المعلومات التي نجمعها',
              '• معلومات الحساب (الاسم، البريد الإلكتروني)\n• بيانات الاستخدام (المهام، الملاحظات)\n• معلومات الجهاز (نوع الجهاز، نظام التشغيل)\n• بيانات الموقع (عند الحاجة للتذكيرات المحلية)',
            ),
            _buildPrivacySection(
              'كيف نستخدم المعلومات',
              '• تقديم وتحسين خدمات التطبيق\n• إرسال الإشعارات والتذكيرات\n• تحليل الاستخدام لتطوير التطبيق\n• تقديم الدعم التقني\n• حماية أمان التطبيق',
            ),
            _buildPrivacySection(
              'مشاركة المعلومات',
              '• لا نبيع أو نؤجر معلوماتك الشخصية\n• قد نشارك معلومات مجهولة للإحصائيات\n• نشارك المعلومات مع مقدمي الخدمات الموثوقين\n• قد نكشف المعلومات لأسباب قانونية',
            ),
            _buildPrivacySection(
              'حماية البيانات',
              '• نستخدم تقنيات التشفير المتقدمة\n• خوادم آمنة ومحمية\n• وصول محدود لموظفينا المخولين\n• مراقبة مستمرة للأمان\n• نسخ احتياطية منتظمة',
            ),
            _buildPrivacySection(
              'حقوقك',
              '• الوصول لمعلوماتك الشخصية\n• تصحيح أو تحديث المعلومات\n• حذف حسابك وبياناتك\n• إيقاف الإشعارات\n• سحب الموافقة على معالجة البيانات',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        children: [
          Icon(Icons.privacy_tip, size: 48, color: Colors.blue[600]),
          SizedBox(height: 16),
          Text(
            'سياسة الخصوصية',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'نحن نهتم بخصوصيتك ونحمي بياناتك الشخصية',
            style: TextStyle(fontSize: 16, color: Colors.blue[700]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection(String title, String content) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[700],
            ),
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
