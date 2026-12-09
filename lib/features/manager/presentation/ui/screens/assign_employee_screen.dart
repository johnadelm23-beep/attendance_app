import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/widgets/state_feedback_widgets.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:attendance_app/features/manager/presentation/cubit/assignments_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/assignments_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AssignEmployeeScreen extends StatefulWidget {
  const AssignEmployeeScreen({
    super.key,
    required this.manager,
    this.preselectedEmployee,
    this.editingAssignment,
  });

  final UserModel manager;
  final UserModel? preselectedEmployee;
  final AssignmentModel? editingAssignment;

  @override
  State<AssignEmployeeScreen> createState() => _AssignEmployeeScreenState();
}

class _AssignEmployeeScreenState extends State<AssignEmployeeScreen> {
  String? _selectedEmployeeId;
  String? _selectedLocationId;
  late AssignmentScheduleType _scheduleType;
  late DateTime _startDate;
  DateTime? _endDate;
  String? _editingAssignmentId;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingAssignment;
    _editingAssignmentId = editing?.id;
    _selectedEmployeeId =
        editing?.employeeId ?? widget.preselectedEmployee?.uid;
    _selectedLocationId = editing?.locationId;
    _scheduleType = editing?.scheduleType ?? AssignmentScheduleType.fixed;
    _startDate =
        editing?.startDate ?? AppDateFormatters.startOfDay(DateTime.now());
    _endDate = editing?.endDate;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : (_endDate ?? _startDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = AppDateFormatters.startOfDay(picked);
        if (_scheduleType == AssignmentScheduleType.daily) {
          _endDate = _startDate;
        } else if (_endDate != null && _endDate!.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = AppDateFormatters.startOfDay(picked);
      }
    });
  }

  void _onScheduleTypeChanged(AssignmentScheduleType type) {
    setState(() {
      _scheduleType = type;
      switch (type) {
        case AssignmentScheduleType.daily:
          _endDate = _startDate;
          break;
        case AssignmentScheduleType.fixed:
          _endDate = null;
          break;
        case AssignmentScheduleType.dateRange:
          _endDate ??= _startDate.add(const Duration(days: 6));
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.manager.isManager) {
      return const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: AppErrorView(
            message: 'غير مصرح لك بإدارة تعيينات مواقع العمل.',
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            _editingAssignmentId == null
                ? 'تعيين موقع عمل'
                : 'تحديث تعيين الموظف',
          ),
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.text,
          elevation: 0,
        ),
        body: BlocConsumer<AssignmentsCubit, AssignmentsState>(
          listener: (context, state) {
            if (state is AssignmentsLoaded && state.feedbackMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.feedbackMessage!),
                  backgroundColor: state.isErrorFeedback
                      ? AppColors.error
                      : null,
                ),
              );
              if (!state.isErrorFeedback && _editingAssignmentId != null) {
                setState(() {
                  _editingAssignmentId = null;
                });
              }
            }
          },
          builder: (context, state) {
            if (state is AssignmentsLoading || state is AssignmentsInitial) {
              return const AppLoadingView(
                message: 'جاري تحميل بيانات التعيين...',
              );
            }

            if (state is AssignmentsFailure) {
              return AppErrorView(
                message: state.message,
                onRetry: () => context.read<AssignmentsCubit>().loadInitialData(
                  selectedEmployeeId: _selectedEmployeeId,
                ),
              );
            }

            final loaded = state as AssignmentsLoaded;
            if (loaded.employees.isEmpty) {
              return const AppEmptyView(
                icon: Icons.people_outline_rounded,
                title: 'لا يوجد موظفون',
                subtitle: 'يجب تسجيل موظف واحد على الأقل قبل إنشاء تعيين.',
              );
            }

            if (loaded.locations.isEmpty) {
              return const AppEmptyView(
                icon: Icons.location_off_outlined,
                title: 'لا توجد مواقع عمل',
                subtitle: 'أضف موقع عمل أولاً من شاشة مواقع العمل.',
              );
            }

            final selectedEmployee = loaded.employees.firstWhere(
              (e) => e.uid == _selectedEmployeeId,
              orElse: () => loaded.employees.first,
            );
            _selectedEmployeeId ??= selectedEmployee.uid;

            final selectedLocation = loaded.locations.firstWhere(
              (l) => l.id == _selectedLocationId,
              orElse: () => loaded.locations.first,
            );
            _selectedLocationId ??= selectedLocation.id;

            return ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                _buildAssignmentFormCard(
                  context,
                  loaded: loaded,
                  selectedEmployee: selectedEmployee,
                  selectedLocation: selectedLocation,
                ),
                SizedBox(height: 20.h),
                Text(
                  'سجل تعيينات ${selectedEmployee.name} (${loaded.history.length})',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 10.h),
                if (loaded.history.isEmpty)
                  const AppEmptyView(
                    icon: Icons.history_rounded,
                    title: 'لا يوجد سجل تعيينات لهذا الموظف',
                    subtitle: 'سيظهر سجل التعيينات هنا بعد الحفظ.',
                  )
                else
                  ...loaded.history.map(
                    (item) => Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _HistoryCard(
                        assignment: item,
                        onEdit: () {
                          setState(() {
                            _editingAssignmentId = item.id;
                            _selectedEmployeeId = item.employeeId;
                            _selectedLocationId = item.locationId;
                            _scheduleType = item.scheduleType;
                            _startDate = item.startDate;
                            _endDate = item.endDate;
                          });
                        },
                        onDeactivate: item.isActive
                            ? () => context
                                  .read<AssignmentsCubit>()
                                  .deactivateAssignment(
                                    assignmentId: item.id,
                                    employeeId: selectedEmployee.uid,
                                  )
                            : null,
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

  Widget _buildAssignmentFormCard(
    BuildContext context, {
    required AssignmentsLoaded loaded,
    required UserModel selectedEmployee,
    required WorkLocationModel selectedLocation,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_editingAssignmentId != null)
            Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'وضع تعديل تعيين قائم',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _editingAssignmentId = null;
                      });
                    },
                    child: const Text('إلغاء التعديل'),
                  ),
                ],
              ),
            ),
          DropdownButtonFormField<String>(
            initialValue: selectedEmployee.uid,
            decoration: const InputDecoration(
              labelText: 'الموظف',
              border: OutlineInputBorder(),
            ),
            items: loaded.employees
                .map(
                  (e) => DropdownMenuItem(
                    value: e.uid,
                    child: Text('${e.name} (${e.phone})'),
                  ),
                )
                .toList(),
            onChanged: _editingAssignmentId != null
                ? null
                : (uid) {
                    if (uid == null) return;
                    setState(() {
                      _selectedEmployeeId = uid;
                    });
                    context.read<AssignmentsCubit>().loadEmployeeHistory(uid);
                  },
          ),
          SizedBox(height: 14.h),
          DropdownButtonFormField<String>(
            initialValue: selectedLocation.id,
            decoration: const InputDecoration(
              labelText: 'موقع العمل',
              border: OutlineInputBorder(),
            ),
            items: loaded.locations
                .map(
                  (loc) =>
                      DropdownMenuItem(value: loc.id, child: Text(loc.name)),
                )
                .toList(),
            onChanged: (locId) {
              if (locId != null) {
                setState(() {
                  _selectedLocationId = locId;
                });
              }
            },
          ),
          SizedBox(height: 16.h),
          Text(
            'نوع التعيين',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          SizedBox(height: 8.h),
          SegmentedButton<AssignmentScheduleType>(
            segments: const [
              ButtonSegment(
                value: AssignmentScheduleType.daily,
                label: Text('يومي'),
              ),
              ButtonSegment(
                value: AssignmentScheduleType.fixed,
                label: Text('ثابت'),
              ),
              ButtonSegment(
                value: AssignmentScheduleType.dateRange,
                label: Text('فترة'),
              ),
            ],
            selected: {_scheduleType},
            onSelectionChanged: (set) => _onScheduleTypeChanged(set.first),
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(isStart: true),
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    'البدء: ${AppDateFormatters.formatShortDate(_startDate)}',
                  ),
                ),
              ),
              if (_scheduleType == AssignmentScheduleType.dateRange) ...[
                SizedBox(width: 10.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isStart: false),
                    icon: const Icon(Icons.event_outlined),
                    label: Text(
                      'الانتهاء: ${AppDateFormatters.formatShortDate(_endDate ?? _startDate)}',
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (_scheduleType == AssignmentScheduleType.fixed)
            Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Text(
                'التعيين الثابت يستمر بدون تاريخ انتهاء حتى يتم تغييره.',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          SizedBox(height: 16.h),
          SizedBox(
            height: 48.h,
            child: ElevatedButton(
              onPressed: loaded.isSubmitting
                  ? null
                  : () {
                      context.read<AssignmentsCubit>().saveAssignment(
                        editingAssignmentId: _editingAssignmentId,
                        employee: selectedEmployee,
                        location: selectedLocation,
                        managerUid: widget.manager.uid,
                        startDate: _startDate,
                        endDate: _scheduleType == AssignmentScheduleType.fixed
                            ? null
                            : (_endDate ?? _startDate),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: loaded.isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      _editingAssignmentId == null
                          ? 'حفظ التعيين'
                          : 'تحديث التعيين',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.assignment,
    required this.onEdit,
    this.onDeactivate,
  });

  final AssignmentModel assignment;
  final VoidCallback onEdit;
  final VoidCallback? onDeactivate;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = assignment.statusOn(now);
    final Color badgeColor = switch (status) {
      AssignmentEffectiveStatus.activeNow => AppColors.success,
      AssignmentEffectiveStatus.upcoming => AppColors.primary,
      AssignmentEffectiveStatus.expired ||
      AssignmentEffectiveStatus.inactive => AppColors.textSecondary,
    };

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  assignment.locationName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  assignment.statusLabelOn(now),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            '${assignment.scheduleTypeLabel} • من ${AppDateFormatters.formatShortDate(assignment.startDate)}'
            '${assignment.endDate == null ? ' (مستمر)' : ' إلى ${AppDateFormatters.formatShortDate(assignment.endDate!)}'}',
            style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
          ),
          if (assignment.isActive) ...[
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: onEdit, child: const Text('تعديل')),
                if (onDeactivate != null)
                  TextButton(
                    onPressed: onDeactivate,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    child: const Text('إنهاء'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
