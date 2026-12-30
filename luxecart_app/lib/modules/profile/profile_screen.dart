import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/auth_repository.dart';
import '../../main.dart';
import '../cart/features/cart/cubit/cart_cubit.dart';
import '../cart/features/products/cubit/product_management_cubit.dart';
import '../cart/features/products/data/repositories/product_repository.dart';
import '../cart/features/products/presentation/screens/manage_products_screen.dart';

final String? kAvatarUrl = null;
final String? kAvatarAsset = null;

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

/// Right-to-left, and follows the dark mode switch in Settings.
class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: themeNotifier,
        builder: (context, mode, _) => Theme(
          data: mode == ThemeMode.dark
              ? ThemeData(
                  colorSchemeSeed: const Color(0xFF10203A),
                  brightness: Brightness.dark,
                )
              : Theme.of(context),
          child: Directionality(textDirection: TextDirection.rtl, child: child),
        ),
      );
}

// ================== 1. Profile Screen ==================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _openProductManagement(BuildContext context) async {
    final navigator = Navigator.of(context);
    final repository = context.read<ProductRepository>();
    var typed = '';
    final sellerId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Seller ID'),
        content: TextField(onChanged: (value) => typed = value),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, typed.trim()),
            child: const Text('فتح'),
          ),
        ],
      ),
    );
    if (sellerId == null || sellerId.isEmpty) return;
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => ProductManagementCubit(repository),
        child: ManageProductsScreen(sellerId: sellerId),
      ),
    ));
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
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
            onPressed: () async {
              final navigator = Navigator.of(context);
              final auth = context.read<AuthRepository>();
              final cart = context.read<CartCubit>();
              Navigator.pop(dialogContext);
              await auth.logout();
              cart.reset();
              navigator.pushNamedAndRemoveUntil(Routes.login, (_) => false);
            },
            child: const Text('خروج'),
          ),
        ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ProfilePage(
      child: Scaffold(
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
                  'حسابي',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: const Text('إدارة المنتجات (للبائع)'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _openProductManagement(context),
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
    ),
    );
  }
}

// ================== 2. Settings Screen ==================
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _ProfilePage(
      child: Scaffold(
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
    return _ProfilePage(
      child: Scaffold(
      appBar: AppBar(title: Text(title)),
      // ===== 5) SingleChildScrollView عشان النص الطويل أو الخط الكبير ميعملش overflow =====
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          content,
          style: const TextStyle(fontSize: 16, height: 1.6),
        ),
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
    return _ProfilePage(
      child: Scaffold(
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
                    const SnackBar(content: Text('إرسال الرسائل لسه مش متاح')),
                  );
                },
                child: const Text('إرسال'),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
