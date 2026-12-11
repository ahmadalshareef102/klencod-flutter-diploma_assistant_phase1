import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'cohort_sheet.dart';
import 'student_form.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final top = MediaQuery.of(context).padding.top;
    final course = app.currentCourse;

    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        // ---------- الترويسة ----------
        Container(
          padding: EdgeInsets.fromLTRB(20, top + 22, 20, 30),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                app.instituteName,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              const Text(
                'مساعد مدرس دبلوم الحاسوب',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () => showCohortSheet(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.layers_outlined,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        app.currentCohort?.name ?? 'الدفعة',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.expand_more,
                          color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // ---------- الإحصائيات ----------
              Row(
                children: <Widget>[
                  Expanded(
                    child: StatCard(
                      icon: Icons.groups_rounded,
                      label: 'طلاب الدفعة',
                      value: '${app.students.length}',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      icon: Icons.layers_rounded,
                      label: 'عدد الدفعات',
                      value: '${app.cohorts.length}',
                      color: AppColors.violet,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StatCard(
                icon: Icons.menu_book_rounded,
                label: 'الدورة الحالية',
                value: course?.name ?? 'لا توجد دورة محددة',
                valueSize: 17,
                color: AppColors.cyan,
              ),

              // ---------- اختصارات ----------
              const SectionTitle('اختصارات سريعة'),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.person_add_alt_1,
                      label: 'إضافة طالب',
                      color: AppColors.primary,
                      onTap: () => showStudentForm(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.event_note_rounded,
                      label: 'الدورات',
                      color: AppColors.cyan,
                      onTap: () => onNavigate(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.backup_rounded,
                      label: 'نسخة احتياطية',
                      color: AppColors.green,
                      onTap: () => onNavigate(3),
                    ),
                  ),
                ],
              ),

              // ---------- الوحدات القادمة ----------
              const SectionTitle('تُضاف في المراحل القادمة'),
              const _ComingSoonGrid(),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ComingSoonGrid extends StatelessWidget {
  const _ComingSoonGrid();

  static const List<(IconData, String, String)> _items =
      <(IconData, String, String)>[
    (Icons.fact_check_rounded, 'الحضور والغياب', 'المرحلة 2'),
    (Icons.quiz_rounded, 'بنك الأسئلة', 'المرحلة 2'),
    (Icons.description_rounded, 'الاختبارات (PDF وHTML)', 'المرحلة 3'),
    (Icons.qr_code_scanner_rounded, 'المسح والتصحيح', 'المرحلة 3'),
    (Icons.grade_rounded, 'الدرجات والتقدير', 'المرحلة 4'),
    (Icons.table_chart_rounded, 'كشوف الدرجات', 'المرحلة 4'),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.3,
      children: <Widget>[
        for (final it in _items)
          Opacity(
            opacity: 0.75,
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: <Widget>[
                  Icon(it.$1, color: cs.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          it.$2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          it.$3,
                          style: TextStyle(
                              fontSize: 10, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
