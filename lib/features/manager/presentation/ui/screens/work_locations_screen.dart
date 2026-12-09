import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/service/location_service.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/widgets/location_coordinate_preview.dart';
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
                        'أضف مواقع العمل بإحداثيات GPS أو من موقعك الحالي لتعيينها للموظفين.',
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
                              'ابدأ بإضافة أول موقع عمل لتتمكن من تعيين الموظفين إليه.',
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
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: _WorkLocationFormSheet(
          existing: existing,
          onSubmit: (name, address, lat, lng, radius) async {
            if (existing == null) {
              return cubit.addLocation(
                name: name,
                address: address,
                latitude: lat,
                longitude: lng,
                allowedRadiusMeters: radius,
                managerUid: manager.uid,
              );
            } else {
              return cubit.updateLocation(
                locationId: existing.id,
                name: name,
                address: address,
                latitude: lat,
                longitude: lng,
                allowedRadiusMeters: radius,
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
                    SizedBox(height: 4.h),
                    Text(
                      location.address,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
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
          LocationCoordinatePreview(
            latitude: location.latitude,
            longitude: location.longitude,
            locationName: location.name,
            allowedRadiusMeters: location.allowedRadiusMeters,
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
  final Future<bool> Function(
    String name,
    String address,
    double lat,
    double lng,
    double radius,
  )
  onSubmit;

  @override
  State<_WorkLocationFormSheet> createState() => _WorkLocationFormSheetState();
}

class _WorkLocationFormSheetState extends State<_WorkLocationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  late final TextEditingController _radiusController;
  bool _isSaving = false;
  bool _isFetchingGps = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _addressController = TextEditingController(text: e?.address ?? '');
    _latController = TextEditingController(
      text: e == null ? '' : e.latitude.toStringAsFixed(6),
    );
    _lngController = TextEditingController(
      text: e == null ? '' : e.longitude.toStringAsFixed(6),
    );
    _radiusController = TextEditingController(
      text:
          (e?.allowedRadiusMeters ??
                  WorkLocationModel.defaultAllowedRadiusMeters)
              .round()
              .toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  Future<void> _fillCurrentLocation() async {
    setState(() => _isFetchingGps = true);
    try {
      final pos = await getIt<LocationService>().getCurrentLocation();
      if (!mounted) return;
      _latController.text = pos.latitude.toStringAsFixed(6);
      _lngController.text = pos.longitude.toStringAsFixed(6);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _isFetchingGps = false);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final lat = double.parse(_latController.text.trim());
    final lng = double.parse(_lngController.text.trim());
    final radius = double.parse(_radiusController.text.trim());

    setState(() => _isSaving = true);
    final success = await widget.onSubmit(
      _nameController.text.trim(),
      _addressController.text.trim(),
      lat,
      lng,
      radius,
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
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null
                    ? 'إضافة موقع عمل جديد'
                    : 'تعديل موقع العمل',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  'ملاحظة: خريطة Google التفاعلية غير مفعلة لعدم وجود مفتاح API، لذا يمكنك إدخال الإحداثيات يدوياً أو التقاط موقعك الحالي عبر GPS.',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الموقع',
                  hintText: 'مثال: الفرع الرئيسي - مدينة نصر',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'أدخل اسم الموقع' : null,
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'العنوان التفصيلي',
                  hintText: 'الشارع، المنطقة، المدينة',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'أدخل العنوان' : null,
              ),
              SizedBox(height: 12.h),
              OutlinedButton.icon(
                onPressed: _isFetchingGps ? null : _fillCurrentLocation,
                icon: _isFetchingGps
                    ? SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded),
                label: const Text('استخدام موقعي الحالي (GPS)'),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        labelText: 'خط العرض (Latitude)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < -90 || parsed > 90) {
                          return 'قيمة غير صالحة';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        labelText: 'خط الطول (Longitude)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < -180 || parsed > 180) {
                          return 'قيمة غير صالحة';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _radiusController,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'نطاق المقارنة المسموح (بالمتر)',
                  helperText: 'يُستخدم لحساب المسافة مقارنةً بموقع التعيين',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed < 10 || parsed > 50000) {
                    return 'أدخل قيمة بين 10 و 50000 متر';
                  }
                  return null;
                },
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
