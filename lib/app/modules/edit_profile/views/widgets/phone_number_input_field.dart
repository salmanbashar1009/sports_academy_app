import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/edit_profile/controllers/edit_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_field/intl_phone_number_field.dart';

class PhoneNumberInputField extends StatelessWidget {
   PhoneNumberInputField({super.key});
  
  final EditProfileController controller = Get.find<EditProfileController>();

  @override
  Widget build(BuildContext context) {
    return Obx(()=>InternationalPhoneNumberInput(
      height: 42.h,
      formatter: MaskedInputFormatter('### ### ## ##'),
      initCountry: CountryCodeModel(
        name: "Bangladesh",
        dial_code: controller.initialCountryDialCode.value,
        code: controller.initialCountryCode.value,
      ),
      betweenPadding: 16.w,
      onInputChanged: (phone) {
        controller.initialPhoneNumber.value = phone.number;
        controller.initialCountryDialCode.value = phone.dial_code;
        controller.initialCountryCode.value = phone.code;
      },
      dialogConfig: DialogConfig(
        backgroundColor: AppColors.primaryColor,
        searchBoxBackgroundColor: AppColors.greyColor.withAlpha(25),
        searchBoxIconColor: AppColors.textColor,
        countryItemHeight: 46.h,
        topBarColor: AppColors.textColor,
        selectedItemColor: AppColors.secondaryColor.withAlpha(28),
        selectedIcon: Padding(
          padding: EdgeInsets.only(left: 10.w),
          child: Image.asset(
            "assets/check.png",
            width: 20,
            fit: BoxFit.fitWidth,
          ),
        ),
        textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textColor
        ),
        searchBoxTextStyle:  Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textColor
        ),
        titleStyle: Theme.of(context).textTheme.titleSmall,
        searchBoxHintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textColor.withAlpha(178),
        ),
      ),
      countryConfig: CountryConfig(
          decoration: BoxDecoration(
            border: Border.all(width: 1, color: AppColors.strokeColor),
            borderRadius: BorderRadius.circular(4.r),
          ),
          noFlag: false,
          textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: Color(0xFF595959)
          )
      ),
      validator: (number) {
        if (number.number.isEmpty) {
          return "The phone number cannot be left emptyssss";
        }
        return null;
      },
      phoneConfig: PhoneConfig(
        focusedColor: AppColors.strokeColor,
        enabledColor: AppColors.strokeColor,
        errorColor:  Colors.red,
        labelStyle: null,
        labelText: null,
        floatingLabelStyle: null,
        focusNode: null,
        radius:4.r,
        hintText: controller.initialPhoneNumber.value,
        borderWidth: 1,
        backgroundColor: Colors.transparent,
        decoration: null,
        popUpErrorText: true,
        autoFocus: false,
        showCursor: false,
        textInputAction: TextInputAction.done,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        errorTextMaxLength: 2,
        errorPadding: const EdgeInsets.only(top: 14),
        errorStyle: const TextStyle(
          color: Colors.red,
          fontSize: 12,
          height: 1,
        ),
        textStyle:  Theme.of(context).textTheme.bodyLarge!,
        hintStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
          color: AppColors.greyColor.withAlpha(178),
        ),
      ),
    ));
  }
}
