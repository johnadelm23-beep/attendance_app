import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/utils/map_launcher_helper.dart';
import 'package:attendance_app/core/widgets/state_feedback_widgets.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:attendance_app/features/manager/presentation/cubit/work_locations_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/work_locations_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WorkLocationsScreen extends StatelessWidget {
  const WorkLocationsScreen({super.key, required this.manager});

  final UserModel manager;

  @override
  Widget build(BuildContext context) {
    if (!manager.isManager) {
      return const Scaffold(
        body: AppErrorView(message: 'غير مصرح لك بإدارة مواقع العمل.'),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openLocationForm(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('إضافة موقع'),
      ),
      body: SafeArea(
        child: BlocConsumer<WorkLocationsCubit, WorkLocationsState>(
          listener: (context, state) {
            if (state is WorkLocationsLoaded && state.feedbackMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.feedbackMessage!),
                  backgroundColor: state.isErrorFeedback
                      ? AppColors.error
                      : null,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is WorkLocationsLoading ||
                state is WorkLocationsInitial) {
              return const AppLoadingView(message: 'جاري تحميل مواقع العمل...');
            }

            if (state is WorkLocationsFailure) {
              return AppErrorView(
                message: state.message,
                onRetry: () =>
                    context.read<WorkLocationsCubit>().loadLocations(),
              );
            }

            final loaded = state as WorkLocationsLoaded;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مواقع العمل (${loaded.locations.length})',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'أضف اسم الموقع ورابط الخريطة ليتمكن الموظفون من فتحه مباشرة.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: loaded.locations.isEmpty
                      ? AppEmptyView(
                          icon: Icons.add_location_alt_outlined,
                          title: 'لا توجد مواقع عمل مسجلة',
                          subtitle:
                              'ابدأ بإضافة أول موقع عمل برابط الخريطة لتعيينه للموظفين.',
                          actionLabel: 'إضافة موقع عمل',
                          onAction: () => _openLocationForm(context),
                        )
                      : RefreshIndicator(
                          onRefresh: () => context
                              .read<WorkLocationsCubit>()
                              .loadLocations(),
                          child: ListView.separated(
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 88.h),
                            itemCount: loaded.locations.length,
                            separatorBuilder: (_, _) => SizedBox(height: 12.h),
                            itemBuilder: (context, index) {
                              final location = loaded.locations[index];
                              return _WorkLocationCard(
                                location: location,
                                isBusy: loaded.isSubmitting,
                                onEdit: () => _openLocationForm(
                                  context,
                                  existing: location,
                                ),
                                onDelete: () =>
                                    _confirmDelete(context, location),
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openLocationForm(
    BuildContext context, {
    WorkLocationModel? existing,
  }) async {
    final cubit = context.read<WorkLocationsCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: _WorkLocationFormSheet(
          existing: existing,
          onSubmit: (name, url, description) async {
            if (existing == null) {
              return cubit.addLocation(
                name: name,
                locationUrl: url,
                description: description,
                managerUid: manager.uid,
              );
            } else {
              return cubit.updateLocation(
                locationId: existing.id,
                name: name,
                locationUrl: url,
                description: description,
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WorkLocationModel location,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف موقع العمل'),
          content: Text(
            'هل تريد حذف "${location.name}"؟ لن يتم الحذف إذا كان الموقع مرتبطاً بتعيينات نشطة.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<WorkLocationsCubit>().deleteLocation(location.id);
    }
  }
}

class _WorkLocationCard extends StatelessWidget {
  const _WorkLocationCard({
    required this.location,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkLocationModel location;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final hasValidUrl = MapLauncherHelper.isValidLocationUrl(
      location.locationUrl,
    );

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    if (location.description.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        location.description,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: isBusy ? null : onEdit,
                tooltip: 'تعديل',
                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              ),
              IconButton(
                onPressed: isBusy ? null : onDelete,
                tooltip: 'حذف',
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.link_rounded,
                  size: 18.sp,
                  color: hasValidUrl ? AppColors.primary : AppColors.textHint,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    hasValidUrl
                        ? location.locationUrl
                        : 'لم يتم إضافة رابط خريطة صالح',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: hasValidUrl
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: hasValidUrl
                          ? AppColors.text
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                OutlinedButton.icon(
                  onPressed: hasValidUrl
                      ? () async {
                          final opened =
                              await MapLauncherHelper.openValidatedUrl(
                                location.locationUrl,
                              );
                          if (!opened && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تعذر فتح رابط موقع العمل'),
                              ),
                            );
                          }
                        }
                      : null,
                  icon: Icon(Icons.open_in_new_rounded, size: 16.sp),
                  label: const Text('فتح'),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'أُنشئ في ${AppDateFormatters.formatShortDate(location.createdAt)}',
            style: TextStyle(fontSize: 11.sp, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

class _WorkLocationFormSheet extends StatefulWidget {
  const _WorkLocationFormSheet({this.existing, required this.onSubmit});

  final WorkLocationModel? existing;
  final Future<bool> Function(String name, String url, String description)
  onSubmit;

  @override
  State<_WorkLocationFormSheet> createState() => _WorkLocationFormSheetState();
}

class _WorkLocationFormSheetState extends State<_WorkLocationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _descriptionController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _urlController = TextEditingController(text: e?.locationUrl ?? '');
    _descriptionController = TextEditingController(text: e?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final success = await widget.onSubmit(
      _nameController.text.trim(),
      _urlController.text.trim(),
      _descriptionController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 20.h + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.existing == null
                          ? 'إضافة موقع عمل جديد'
                          : 'تعديل موقع العمل',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'إغلاق',
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'اسم موقع العمل',
                  hintText: 'مثال: مشروع القاهرة',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'أدخل اسم الموقع' : null,
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'رابط موقع العمل (URL)',
                  hintText: 'https://maps.app.goo.gl/example',
                  border: OutlineInputBorder(),
                ),
                validator: MapLauncherHelper.validateLocationUrl,
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'وصف الموقع (اختياري)',
                  hintText: 'ملاحظات أو تفاصيل إضافية للوصول للموقع',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 18.h),
              SizedBox(
                height: 48.h,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.existing == null
                              ? 'حفظ الموقع'
                              : 'حفظ التعديلات',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
