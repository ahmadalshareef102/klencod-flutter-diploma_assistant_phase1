import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../core/widgets.dart';
import 'cohort_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editInstitute(BuildContext context) async {
    final app = AppScope.read(context);
    final name = await askText(
      context,
      title: 'اسم المعهد',
      label: 'اسم المعهد (يظهر في الترويسات)',
      initial: app.instituteName,
    );
    if (name == null) return;
    await app.setInstituteName(name);
  }

  Future<void> _export(BuildContext context) async {
    final app = AppScope.read(context);
    try {
      final json = await app.exportBackup();
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, 'diploma_backup_${fileStamp()}.json'));
      await file.writeAsString(json);
      await Share.shareXFiles(
        <XFile>[XFile(file.path)],
        text: 'نسخة احتياطية - مساعد مدرس دبلوم الحاسوب',
      );
    } catch (e) {
      if (context.mounted) showSnack(context, 'تعذّر إنشاء النسخة: $e');
    }
  }

  Future<void> _import(BuildContext context) async {
    final app = AppScope.read(context);
    try {
      final res = await FilePicker.platform.pickFiles(type: FileType.any);
      final path = res?.files.single.path;
      if (path == null) return;
      if (!context.mounted) return;
      final ok = await confirmDialog(
        context,
        title: 'استعادة نسخة احتياطية',
        message: 'ستُستبدل كل البيانات الحالية ببيانات الملف المختار. هل تريد المتابعة؟',
        confirmText: 'استعادة',
        danger: true,
      );
      if (!ok) return;
      final text = await File(path).readAsString();
      await app.importBackup(text);
      if (context.mounted) showSnack(context, 'تمت استعادة النسخة الاحتياطية');
    } on FormatException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    } catch (e) {
      if (context.mounted) showSnack(context, 'تعذّرت الاستعادة: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: <Widget>[
          const SectionTitle('عام'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.apartment_rounded,
                      color: AppColors.primary),
                  title: const Text('اسم المعهد'),
                  subtitle: Text(app.instituteName),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editInstitute(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.layers_outlined, color: AppColors.violet),
                  title: const Text('الدفعات'),
                  subtitle: Text(app.currentCohort?.name ?? ''),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => showCohortSheet(context),
                ),
              ],
            ),
          ),
          const SectionTitle('المظهر'),
          AppCard(
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const <ButtonSegment<ThemeMode>>[
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_outlined),
                    label: Text('تلقائي'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('فاتح'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('داكن'),
                  ),
                ],
                selected: <ThemeMode>{app.themeMode},
                onSelectionChanged: (s) => app.setThemeMode(s.first),
              ),
            ),
          ),
          const SectionTitle('النسخ الاحتياطي'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.upload_file_outlined,
                      color: AppColors.green),
                  title: const Text('تصدير نسخة احتياطية'),
                  subtitle: const Text('ملف JSON يحوي كل بياناتك، أرسله لنفسك أو احفظه'),
                  onTap: () => _export(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download_outlined,
                      color: AppColors.amber),
                  title: const Text('استعادة نسخة احتياطية'),
                  subtitle: const Text('يستبدل البيانات الحالية بمحتوى الملف'),
                  onTap: () => _import(context),
                ),
              ],
            ),
          ),
          const SectionTitle('حول التطبيق'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('مساعد مدرس دبلوم الحاسوب',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  'الإصدار 1.0.0 — المرحلة الأولى: الطلاب والدفعات والدورات.\nالبيانات محفوظة على جوالك فقط ولا تحتاج إنترنت.',
                  style: TextStyle(color: cs.onSurfaceVariant, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
