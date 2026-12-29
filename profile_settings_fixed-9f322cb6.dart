import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const MyApp());
}

// استخدام ValueNotifier للتحكم في الثيم (Dark/Light Mode) بسهولة دون حزم خارجية
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

// ================== صورة البروفايل ==================
// حط لينك الصورة هنا لما تكون جاهزة، مثال:
// final String? kAvatarUrl = 'https://example.com/me.jpg';
// سيبها null وهيظهر دايرة ملوّنة بأيقونة شخص (من غير أي نت).
final String? kAvatarUrl = null;

// ولو الصورة عندك جوه المشروع بدل اللينك، حطها هنا:
// final String? kAvatarAsset = 'assets/avatar.png';
// ومتنساش تضيفها في pubspec.yaml تحت flutter: ثم assets:
final String? kAvatarAsset = null;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Profile & Settings',
          // ===== 1) تعريب التطبيق كله: اللغة عربي والاتجاه RTL =====
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.blue,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.blue,
            brightness: Brightness.dark,
          ),
          themeMode: currentMode,
          home: const ProfileScreen(),
        );
      },
    );
  }
}

// ===== 3 + 4) الأفاتار =====
// لو في صورة حقيقية بنعرض الصورة لوحدها من غير child،
// عشان الأيقونة متترسمش فوق الصورة.
class ProfileAvatar extends StatelessWidget {
  final double radius;

  const ProfileAvatar({super.key, this.radius = 50});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    if (kAvatarAsset != null && kAvatarAsset!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(kAvatarAsset!),
      );
    }

    if (kAvatarUrl != null && kAvatarUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(kAvatarUrl!),
      );
    }

    // الافتراضي: دايرة ملوّنة بأيقونة شخص، من غير أي صورة من النت
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Icon(
        Icons.person,
        size: radius,
        color: scheme.onPrimaryContainer,
      ),
    );
  }
}

// ================== 1. Profile Screen ==================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج من التطبيق؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              // ===== 6) بناخد الـ messenger قبل ما نقفل الديالوج =====
              // لأن الـ context بتاع الديالوج بيتلغي بعد pop،
              // والبحث عنه بعد كده بيرمي "deactivated widget".
              final ScaffoldMessengerState messenger =
                  ScaffoldMessenger.of(context);
              Navigator.pop(dialogContext);

              // TODO: هنا التسجيل الحقيقي بدل الرسالة بس:
              // 1) امسح التوكن من التخزين الآمن (flutter_secure_storage أو shared_preferences).
              // 2) صفّر أي state محفوظ للمستخدم.
              // 3) ودّي المستخدم لشاشة الدخول:
              //    Navigator.of(context).pushAndRemoveUntil(
              //      MaterialPageRoute(builder: (_) => const LoginScreen()),
              //      (route) => false,
              //    );
              messenger.showSnackBar(
                const SnackBar(content: Text('تم تسجيل الخروج بنجاح')),
              );
            },
            child: const Text('خروج'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'الإعدادات',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // قسم بيانات المستخدم
          const Center(
            child: Column(
              children: [
                ProfileAvatar(radius: 50),
                SizedBox(height: 12),
                Text(
                  'أحمد محمد',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                // ===== 2) الإيميل لاتيني: LTR عشان الحروف والرموز تترتب صح =====
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'ahmed.mohamed@example.com',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                SizedBox(height: 4),
                // ===== 2) رقم التليفون لاتيني: LTR عشان الأرقام متتقلبش =====
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '+20 100 000 0000',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),

          // خيارات القائمة
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('الإعدادات (Settings)'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('سياسة الخصوصية (Privacy Policy)'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const InfoPage(
                  title: 'سياسة الخصوصية',
                  content:
                      'نحن نحترم خصوصيتك ونلتزم بحماية بياناتك الشخصية.\n\n'
                      '1. جمع البيانات: نجمع فقط البيانات اللازمة لتحسين تجربتك.\n'
                      '2. استخدام البيانات: لا نشارك بياناتك مع أي طرف ثالث دون موافقتك.\n'
                      '3. الأمان: نستخدم أحدث تقنيات التشفير لحماية حسابك.',
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('من نحن (About Us)'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const InfoPage(
                  title: 'من نحن',
                  content:
                      'نحن فريق تطوير نسعى لتقديم أفضل تجربة تسوق إلكتروني سهلة وسريعة وآمنة.\n\n'
                      'الإصدار: 1.0.0\n'
                      'تم التطوير باستخدام Flutter.',
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.contact_support_outlined),
            title: const Text('تواصل معنا (Contact Us)'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ContactUsScreen()),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'تسجيل الخروج (Logout)',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => _showLogoutDialog(context),
          ),
        ],
      ),
    );
  }
}

// ================== 2. Settings Screen ==================
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        children: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (context, mode, _) {
              final bool isDark = mode == ThemeMode.dark;
              return SwitchListTile(
                secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                title: const Text('الوضع الداكن (Dark Mode)'),
                subtitle: Text(isDark ? 'مفعل' : 'غير مفعل'),
                value: isDark,
                onChanged: (bool value) {
                  themeNotifier.value =
                      value ? ThemeMode.dark : ThemeMode.light;
                },
              );
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.language),
            title: Text('اللغة'),
            subtitle: Text('العربية'),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('الإشعارات'),
            subtitle: Text('مفعلة'),
          ),
        ],
      ),
    );
  }
}

// ================== 3. Info Page (Privacy Policy & About Us) ==================
class InfoPage extends StatelessWidget {
  final String title;
  final String content;

  const InfoPage({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      // ===== 5) SingleChildScrollView عشان النص الطويل أو الخط الكبير ميعملش overflow =====
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          content,
          style: const TextStyle(fontSize: 16, height: 1.6),
        ),
      ),
    );
  }
}

// ================== 4. Contact Us Screen ==================
class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تواصل معنا')),
      // ===== 5) صفحة قابلة للسكرول عشان الكيبورد ما يعملش overflow =====
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Card(
              child: ListTile(
                leading: Icon(Icons.email_outlined),
                title: Text('البريد الإلكتروني'),
                // الإيميل لاتيني برضه: LTR
                subtitle: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text('support@example.com'),
                ),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.phone_outlined),
                title: Text('رقم الهاتف'),
                // ===== 2) الرقم LTR عشان الأرقام متتقلبش =====
                subtitle: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text('+20 100 000 0000'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const TextField(
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'اكتب رسالتك هنا...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // نقفل الكيبورد قبل الرسالة
                  FocusScope.of(context).unfocus();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم إرسال رسالتك بنجاح!')),
                  );
                },
                child: const Text('إرسال'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
