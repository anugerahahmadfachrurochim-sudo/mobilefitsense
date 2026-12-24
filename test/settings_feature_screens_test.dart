import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/data/models/settings_content.dart';
import 'package:mobile/data/services/preferences_service.dart';
import 'package:mobile/features/personalization/screens/settings/account_settings_screen.dart';
import 'package:mobile/features/personalization/screens/settings/help/help_about_screen.dart';
import 'package:mobile/features/personalization/screens/settings/help/help_detail_screen.dart';
import 'package:mobile/features/personalization/screens/settings/help/help_faq_screen.dart';
import 'package:mobile/features/personalization/screens/settings/help/support/support_screen.dart';
import 'package:mobile/features/personalization/screens/settings/help/support/technical/technical_issue_screen.dart';
import 'package:mobile/features/personalization/screens/settings/health_data_settings_screen.dart';
import 'package:mobile/features/personalization/screens/settings/notification_settings_screen.dart';
import 'package:mobile/features/personalization/screens/settings/privacy/privacy_detail_screen.dart';
import 'package:mobile/features/personalization/screens/settings/privacy_security_screen.dart';
import 'package:mobile/features/personalization/screens/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('account settings exposes profile and account controls', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AccountSettingsScreen()));

    expect(find.text('Pengaturan akun'), findsOneWidget);
    expect(find.text('Edit profil'), findsOneWidget);
    expect(find.text('Bahasa'), findsOneWidget);
    expect(find.text('Tampilan'), findsOneWidget);
    expect(find.text('Keamanan akun'), findsOneWidget);
  });

  testWidgets('notification settings persists detailed preferences', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationSettingsScreen(preferences: PreferencesService()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan notifikasi'), findsOneWidget);
    expect(find.text('Pusat notifikasi'), findsOneWidget);
    expect(find.text('Pengingat latihan'), findsOneWidget);
    expect(find.text('Peringatan kesehatan'), findsOneWidget);
    expect(find.text('Insight mingguan'), findsOneWidget);

    await tester.tap(find.text('Pengingat latihan'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(PreferencesService.notificationWorkoutKey), isFalse);
  });

  testWidgets('health data settings exposes data domains and history actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: HealthDataSettingsScreen()),
    );

    expect(find.text('Kesehatan & Data'), findsOneWidget);
    expect(find.text('Kesehatan & data'), findsOneWidget);
    expect(find.text('Pusat data kesehatan'), findsOneWidget);
    expect(find.text('Data tubuh'), findsOneWidget);
    expect(find.text('Riwayat pengukuran'), findsOneWidget);
    expect(find.text('Kualitas dan sumber data'), findsOneWidget);
  });

  testWidgets('privacy screen exposes permission and data lifecycle controls', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacySecurityScreen()));

    expect(find.text('Privasi & keamanan'), findsOneWidget);
    expect(find.text('Izin lokasi'), findsOneWidget);
    expect(find.text('Kebijakan privasi'), findsOneWidget);
    expect(find.text('Ekspor data'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Hapus akun'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Hapus akun'), findsOneWidget);
  });

  testWidgets('privacy hero points open their controls', (tester) async {
    Future<SettingsContentPage> loader({
      required String page,
      required String locale,
    }) async {
      return SettingsContentPage(
        page: page,
        locale: locale,
        items: const [
          SettingsContentItem(
            key: 'privacy.hero',
            page: 'privacy',
            section: 'overview',
            contentType: 'hero',
            title: 'Privasi & keamanan',
            points: [
              SettingsContentPoint(
                title: 'Minimalkan data',
                body: 'Masukkan hanya data yang diperlukan.',
              ),
              SettingsContentPoint(
                title: 'Transparan',
                body: 'Tujuan penggunaan data dijelaskan.',
              ),
              SettingsContentPoint(
                title: 'Bisa ditinjau',
                body: 'Minta salinan datamu kapan saja.',
              ),
            ],
          ),
          SettingsContentItem(
            key: 'privacy.policy',
            page: 'privacy',
            section: 'documents',
            contentType: 'document',
            title: 'Kebijakan privasi',
            body: 'Isi kebijakan privasi dari backend.',
          ),
        ],
      );
    }

    await tester.pumpWidget(
      MaterialApp(home: PrivacySecurityScreen(contentLoader: loader)),
    );
    await tester.pumpAndSettle();

    final point = find.text('Transparan');
    await tester.ensureVisible(point);
    await tester.tap(point);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('Isi kebijakan privasi dari backend.'), findsOneWidget);
  });

  testWidgets('privacy deletion points open their own page', (tester) async {
    Future<SettingsContentPage> loader({
      required String page,
      required String locale,
    }) async {
      return SettingsContentPage(
        page: page,
        locale: locale,
        items: const [
          SettingsContentItem(
            key: 'privacy.hero',
            page: 'privacy',
            section: 'overview',
            contentType: 'hero',
            title: 'Privasi & keamanan',
          ),
          SettingsContentItem(
            key: 'privacy.delete',
            page: 'privacy',
            section: 'data',
            contentType: 'destructive',
            title: 'Hapus akun',
            subtitle: 'Hapus akun Firebase dan data terkait.',
            points: [
              SettingsContentPoint(
                title: 'Sebelum menghapus',
                body: 'Ekspor dulu.',
              ),
              SettingsContentPoint(
                title: 'Login ulang',
                body: 'Masuk kembali.',
              ),
              SettingsContentPoint(
                title: 'Tidak dapat dibatalkan',
                body: 'Pastikan keputusan.',
              ),
            ],
          ),
        ],
      );
    }

    await tester.pumpWidget(
      MaterialApp(home: PrivacySecurityScreen(contentLoader: loader)),
    );
    await tester.pumpAndSettle();

    final point = find.text('Tidak dapat dibatalkan');
    await tester.scrollUntilVisible(
      point,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(point);
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyDetailScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PrivacyDetailScreen),
        matching: find.text('Hapus akun'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('privacy screen reports reauthentication failures distinctly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PrivacySecurityScreen(
          deleteAccount: () async {
            throw FirebaseAuthException(code: 'requires-recent-login');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Hapus akun'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Hapus akun'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hapus akun').last);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Sesi keamanan sudah kedaluwarsa. Masuk kembali untuk mengonfirmasi identitas, lalu coba hapus akun lagi.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Akun belum bisa dihapus. Periksa koneksi atau hubungi dukungan jika masalah berlanjut.',
      ),
      findsNothing,
    );
  });

  testWidgets('help and about screen exposes support and app information', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HelpAboutScreen()));

    expect(find.text('Bantuan & Tentang'), findsOneWidget);
    expect(find.text('Bantuan & tentang'), findsOneWidget);
    expect(find.text('Pusat bantuan'), findsOneWidget);
    expect(find.text('Pertanyaan yang sering ditanyakan'), findsOneWidget);
    expect(find.text('Lisensi open source'), findsOneWidget);
    expect(find.text('Versi aplikasi'), findsOneWidget);
  });

  testWidgets('help FAQ items open their own page', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HelpAboutScreen()));

    final faq = find.text('Bagaimana cara mengubah profil?');
    await tester.ensureVisible(faq);
    await tester.tap(faq);
    await tester.pumpAndSettle();

    expect(find.byType(HelpDetailScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HelpDetailScreen),
        matching: find.text('Bagaimana cara mengubah profil?'),
      ),
      findsWidgets,
    );
    expect(find.textContaining('Lengkapi field'), findsOneWidget);
  });

  testWidgets('help FAQ page links to the matching settings screen', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HelpAboutScreen()));

    final faq = find.text('Bagaimana cara mengubah profil?');
    await tester.ensureVisible(faq);
    await tester.tap(faq);
    await tester.pumpAndSettle();

    expect(find.byType(HelpDetailScreen), findsOneWidget);
    final action = find.widgetWithText(FilledButton, 'Akun');
    expect(action, findsOneWidget);

    await tester.tap(action);
    await tester.pumpAndSettle();

    expect(find.byType(AccountSettingsScreen), findsOneWidget);
  });

  testWidgets('help points open their useful screen', (tester) async {
    Future<SettingsContentPage> loader({
      required String page,
      required String locale,
    }) async {
      return SettingsContentPage(
        page: page,
        locale: locale,
        items: const [
          SettingsContentItem(
            key: 'help.hero',
            page: 'help',
            section: 'overview',
            contentType: 'hero',
            title: 'Bantuan & tentang',
            points: [
              SettingsContentPoint(
                title: 'Jawaban cepat',
                body: 'Buka pertanyaan yang sesuai.',
              ),
            ],
          ),
        ],
      );
    }

    await tester.pumpWidget(
      MaterialApp(home: HelpAboutScreen(contentLoader: loader)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Jawaban cepat'));
    await tester.pumpAndSettle();

    expect(find.byType(HelpFaqScreen), findsOneWidget);
    expect(find.text('Pertanyaan Yang Sering Ditanyakan'), findsOneWidget);
    expect(find.text('Bagaimana cara mengubah profil?'), findsOneWidget);
  });

  testWidgets('support screen offers the address to copy', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HelpSupportScreen()));

    expect(find.text('Hubungi Dukungan'), findsOneWidget);
    expect(find.text('support@fitsense.app'), findsOneWidget);
    expect(find.byIcon(Icons.copy_outlined), findsOneWidget);
    expect(find.text('Salin email'), findsOneWidget);
  });

  testWidgets('support checklist points open their screens', (tester) async {
    Future<SettingsContentPage> loader({
      required String page,
      required String locale,
    }) async {
      return SettingsContentPage(
        page: page,
        locale: locale,
        items: const [
          SettingsContentItem(
            key: 'help.support',
            page: 'help',
            section: 'support',
            contentType: 'item',
            title: 'Hubungi dukungan',
            body: 'Email support@fitsense.app.',
            points: [
              SettingsContentPoint(
                title: 'Masalah teknis',
                body: 'Sertakan langkah reproduksi.',
              ),
              SettingsContentPoint(
                title: 'Masalah data',
                body: 'Sertakan jenis data.',
              ),
            ],
          ),
        ],
      );
    }

    await tester.pumpWidget(
      MaterialApp(home: HelpSupportScreen(contentLoader: loader)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Masalah teknis'));
    await tester.pumpAndSettle();

    expect(find.byType(TechnicalIssueScreen), findsOneWidget);
  });

  testWidgets('settings hub navigates to separate feature screens', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

    expect(find.text('Pusat Pengaturan'), findsOneWidget);
    expect(find.text('Akun'), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Kesehatan & data'), findsOneWidget);
    expect(find.text('Privasi & keamanan'), findsOneWidget);
    expect(find.text('Bantuan & tentang'), findsOneWidget);

    await tester.tap(find.text('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan notifikasi'), findsOneWidget);
  });

  testWidgets('settings hub renders backend content for the active locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          contentLoader: ({required page, required locale}) async {
            return SettingsContentPage(
              page: page,
              locale: locale,
              items: [
                SettingsContentItem(
                  key: 'settings.hero',
                  page: page,
                  section: 'overview',
                  contentType: 'hero',
                  title: 'Backend settings title',
                ),
                SettingsContentItem(
                  key: 'settings.account',
                  page: page,
                  section: 'sections',
                  contentType: 'item',
                  title: 'Backend account',
                  subtitle: 'Backend account subtitle',
                ),
              ],
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Backend Settings Title'), findsOneWidget);
    expect(find.text('Backend account'), findsOneWidget);
  });
}
