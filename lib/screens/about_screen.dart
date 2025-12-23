import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عن التطبيق والمركز'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // شعار التطبيق
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.medical_services,
                size: 60,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            // اسم التطبيق
            Text(
              'مدير المهام المتقدم',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'الإصدار 2.0.0',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).hintColor,
              ),
            ),

            const SizedBox(height: 30),

            // قسم: من نحن (نيوسكان التشخيصي)
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'مركز نيوسكان التشخيصي',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2E7D32), // أخضر طبي
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'أحدث مركز تشخيصي للأشعة والمختبرات في اليمن',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'يضم أحدث الأجهزة التشخيصية وبإشراف نخبة من كبار '
                      'الاستشاريين والأخصائيين لتقديم أدق نتائج التشخيص. '
                      'إيماننا بأن العلاج الصحيح يبدأ من التشخيص الدقيق.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // رؤيتنا
            _buildValueCard(
              title: 'رؤيتنا',
              content:
                  'الريادة المحلية والتميز الإقليمي في تقديم خدمات '
                  'الأشعة التشخيصية والمختبرات.',
              icon: Icons.visibility,
              color: Colors.blue,
            ),

            // رسالتنا
            _buildValueCard(
              title: 'رسالتنا',
              content:
                  'نسعى للإسهام في خدمة المجتمع صحياً من خلال تقديم '
                  'خدمات تشخيصية ذات جودة عالية، بأحدث التقنيات '
                  'المتطورة، وبكادر طبي متميز.',
              icon: Icons.flag,
              color: Colors.green,
            ),

            // قيمنا
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.flag, color: Colors.orange),
                        const SizedBox(width: 10),
                        Text(
                          'قيمنا',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    _buildValueItem('سلامة وخصوصية المريض', Icons.security),
                    _buildValueItem('الرعاية والاحترام', Icons.favorite),
                    _buildValueItem('الالتزام بأخلاقيات المهنة', Icons.gavel),
                    _buildValueItem('الجودة والتطوير المستمر', Icons.star),
                    _buildValueItem('العمل بروح الفريق الواحد', Icons.group),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // معلومات الاتصال
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'معلومات الاتصال',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),

                    const SizedBox(height: 15),

                    _buildContactInfo(
                      icon: Icons.location_on,
                      text: 'صنعاء - شارع الزبيري - تقاطع شارع هائل',
                      color: Colors.red,
                      onTap: () => _launchURL(
                        'https://maps.google.com/?q=صنعاء شارع الزبيري',
                      ),
                    ),

                    _buildContactInfo(
                      icon: Icons.phone,
                      text: '01 576 666',
                      subText: 'الهاتف الثابت',
                      color: Colors.green,
                      onTap: () => _launchURL('tel:01576666'),
                    ),

                    _buildContactInfo(
                      icon: Icons.phone_android,
                      text: '770576666',
                      subText: 'الهاتف المحمول',
                      color: Colors.green,
                      onTap: () => _launchURL('tel:770576666'),
                    ),

                    _buildContactInfo(
                      icon: Icons.email,
                      text: 'newscan.yemen@gmail.com',
                      color: Colors.blue,
                      onTap: () => _launchURL('mailto:newscan.yemen@gmail.com'),
                    ),

                    _buildContactInfo(
                      icon: Icons.language,
                      text: 'www.newscanyemen.com',
                      color: Colors.purple,
                      onTap: () => _launchURL('https://www.newscanyemen.com'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // روابط التواصل الاجتماعي
            Text(
              'تابعنا على وسائل التواصل',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),

            const SizedBox(height: 15),

            Wrap(
              spacing: 15,
              runSpacing: 15,
              alignment: WrapAlignment.center,
              children: [
                _buildSocialButton(
                  icon: Icons.facebook,
                  label: 'فيسبوك',
                  color: const Color(0xFF1877F2),
                  onTap: () =>
                      _launchURL('https://www.facebook.com/newscan.yemen'),
                ),

                _buildSocialButton(
                  icon: Icons.camera_alt,
                  label: 'انستجرام',
                  color: const Color(0xFFE4405F),
                  onTap: () => _launchURL(
                    'https://www.instagram.com/newscan_diagnostic_center/',
                  ),
                ),

                _buildSocialButton(
                  icon: Icons.link,
                  label: 'تويتر',
                  color: const Color(0xFF1DA1F2),
                  onTap: () => _launchURL('https://twitter.com/newscanyemen'),
                ),

                _buildSocialButton(
                  icon: Icons.play_arrow,
                  label: 'يوتيوب',
                  color: const Color(0xFFFF0000),
                  onTap: () =>
                      _launchURL('https://www.youtube.com/@newscanyemen'),
                ),

                _buildSocialButton(
                  icon: Icons.language,
                  label: 'الموقع',
                  color: Colors.purple,
                  onTap: () => _launchURL('https://www.newscanyemen.com'),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // فريق تطوير التطبيق
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'فريق تطوير التطبيق',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),

                    const SizedBox(height: 15),

                    ListTile(
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).primaryColor.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).primaryColor,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.engineering,
                          color: Theme.of(context).primaryColor,
                          size: 30,
                        ),
                      ),
                      title: const Text(
                        'المهندس صادق أحمد غالب الكامل',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('رئيس قسم نظم المعلومات'),
                          SizedBox(height: 5),
                          Text(
                            'تطوير وتصميم تطبيقات Flutter',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    const Divider(),

                    const ListTile(
                      leading: Icon(Icons.code, color: Colors.green),
                      title: Text('تطوير Flutter'),
                      subtitle: Text('برمجة وتطوير التطبيق بالكامل'),
                    ),

                    const ListTile(
                      leading: Icon(
                        Icons.design_services,
                        color: Colors.orange,
                      ),
                      title: Text('تصميم الواجهات'),
                      subtitle: Text('تصميم UX/UI وتجربة المستخدم'),
                    ),

                    const ListTile(
                      leading: Icon(Icons.storage, color: Colors.purple),
                      title: Text('إدارة البيانات'),
                      subtitle: Text('قواعد البيانات والتخزين المحلي'),
                    ),

                    const ListTile(
                      leading: Icon(Icons.phone_android, color: Colors.blue),
                      title: Text('دعم المنصات'),
                      subtitle: Text('Android, iOS, Windows, Web'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // تطبيقاتنا الأخرى
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'تطبيقاتنا الأخرى',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),

                    const SizedBox(height: 15),

                    _buildAppCard(
                      context: context,
                      icon: Icons.calendar_today,
                      title: 'حجوزات العيادات',
                      description: 'حجز مواعيد طبية الكترونياً',
                      color: const Color(0xFF2E7D32),
                    ),

                    _buildAppCard(
                      context: context,
                      icon: Icons.medical_information,
                      title: 'السجل الطبي',
                      description: 'إدارة السجلات الطبية للمرضى',
                      color: Colors.blue,
                    ),

                    _buildAppCard(
                      context: context,
                      icon: Icons.inventory,
                      title: 'مستودع الأدوية',
                      description: 'إدارة مخزون الأدوية والمستلزمات',
                      color: Colors.orange,
                    ),

                    _buildAppCard(
                      context: context,
                      icon: Icons.analytics,
                      title: 'الإحصائيات الطبية',
                      description: 'تقارير وإحصائيات طبية',
                      color: Colors.purple,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // حقوق النشر
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    'مدير المهام المتقدم',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'تم التطوير بواسطة قسم نظم المعلومات\n'
                    'مركز نيوسكان التشخيصي',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'جميع الحقوق محفوظة © 2024\n'
                    'نيوسكان التشخيصي - صنعاء، اليمن',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValueCard({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              content,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValueItem(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  Widget _buildContactInfo({
    required IconData icon,
    required String text,
    String? subText,
    required Color color,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(text),
      subtitle: subText != null ? Text(subText) : null,
      onTap: onTap,
      trailing: onTap != null ? const Icon(Icons.open_in_new, size: 16) : null,
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),

        const SizedBox(height: 8),

        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildAppCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تطبيق $title - قيد التطوير'),
              backgroundColor: color,
            ),
          );
        },
      ),
    );
  }
}
