import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BuildHeader extends StatelessWidget {
  const BuildHeader({
    super.key,
    required this.textOne,
    required this.textTwo,
    this.textThree,
    this.icon,
  });
  final String textOne;
  final String textTwo;
  final String? textThree;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Container(
        //   width: 58.w,
        //   height: 58.h,
        //   decoration: BoxDecoration(
        //     color: AppColors.primaryColor,
        //     borderRadius: BorderRadius.circular(18.r),
        //   ),
        //   child: Icon(icon, color: Colors.white, size: 30.sp),
        // ),
        // SizedBox(height: 24.h),
        Text(
          textOne,
          style: TextStyle(
            fontSize: 32.sp,
            fontFamily: "AppFont",
            fontWeight: FontWeight.bold,
            color: AppColors.textColor,
            height: 1.4,
          ),
        ),
        Text(
          textTwo,
          style: TextStyle(
            fontSize: 25.sp,
            fontFamily: "AppFont",
            fontWeight: FontWeight.bold,
            color: AppColors.primaryColor,
            height: 1.4,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          textThree ?? "",
          style: TextStyle(
            fontSize: 14.sp,
            fontFamily: "AppFont",
            color: AppColors.secondaryTextColor,
            height: 1.8,
          ),
        ),
      ],
    );
  }
}
//
//           ,

//          ,

//           ,
