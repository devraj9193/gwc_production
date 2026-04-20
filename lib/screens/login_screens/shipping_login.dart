import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../controller/providers/auth_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../common_widget/button/button_widget.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';

class ShippingLogin extends StatefulWidget {
  const ShippingLogin({Key? key}) : super(key: key);

  @override
  State<ShippingLogin> createState() => _ShippingLoginState();
}

class _ShippingLoginState extends State<ShippingLogin> {
  final formKey = GlobalKey<FormState>();
  bool passwordVisible = false;
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  @override
  void dispose() {
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final responsive = ResponsiveHelper(context);
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: responsive.isMobile
            ? Column(
                children: [
                  if (!isKeyboardVisible)
                    SizedBox(
                      height: 35.h,
                      width: double.infinity,
                      child: Image.asset(
                        "assets/images/Group 5022.png",
                        fit: BoxFit.cover,
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: buildForm(auth, responsive),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: Image.asset(
                      "assets/images/Group 5022.png",
                      fit: BoxFit.cover,
                    ),
                  ),
                  Expanded(child: buildForm(auth, responsive)),
                ],
              ),
      ),
    );
  }

  Widget buildForm(AuthProvider auth, ResponsiveHelper responsive) {
    return Form(
      key: formKey,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/logo.png", height: 10.h),
            SizedBox(height: 2.h),
            SelectableText("WELCOME TO", style: LoginScreen().welcomeText()),
            SelectableText("Shipping App",
                style: LoginScreen().doctorAppText()),
            SizedBox(height: 4.h),
            buildTextFieldHeading("Email"),
            CustomTextField(
              controller: auth.emailController,
              height: 6.h,
              hintText: "Email",
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              borderType: TextFieldBorderType.full,
              focusNode: emailFocusNode,
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(passwordFocusNode);
              },
              prefixIcon: Icons.mail_outline_sharp,
              suffixWidget: buildEmailSuffix(auth),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your Email ID';
                }
                if (!RegExp(
                        r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
                    .hasMatch(value)) {
                  return 'Please enter a valid Email ID';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),
            buildTextFieldHeading("Password"),
            CustomTextField(
              height: 6.h,
              controller: auth.passwordController,
              hintText: "Password",
              textInputAction: TextInputAction.done,
              focusNode: passwordFocusNode,
              obscureText: !passwordVisible,
              borderType: TextFieldBorderType.full,
              prefixIcon: Icons.lock_outline_sharp,
              suffixWidget: InkWell(
                onTap: () => setState(() => passwordVisible = !passwordVisible),
                child: Icon(
                  passwordVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: passwordVisible ? Colors.teal : Colors.grey,
                ),
              ),
              onFieldSubmitted: (_) async {
                if (formKey.currentState!.validate()) {
                  await auth.buildLogin(context);
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter a password";
                }
                if (value.length < 6) {
                  return "Password must be at least 6 characters long";
                }
                return null;
              },
            ),
            SizedBox(height: 5.h),
            Center(
              child: IntrinsicWidth(
                child: ButtonWidget(
                  text: "Login",
                  onPressed: auth.isLoginLoading
                      ? null
                      : () {
                          if (formKey.currentState!.validate()) {
                            auth.buildLogin(context);
                          }
                        },
                  isLoading: auth.isLoginLoading,
                  radius: 8,
                  fontSize: fontSize11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextFieldHeading(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 0.w, bottom: 1.5.h),
      child: SelectableText(
        title,
        style: TextStyle(
          fontFamily: fontMedium,
          color: gBlackColor,
          fontSize: fontSize13,
        ),
      ),
    );
  }

  Widget buildEmailSuffix(AuthProvider provider) {
    final text = provider.emailController.text;
    final isValid = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
        .hasMatch(text);

    if (text.isEmpty) return const SizedBox();
    if (!isValid) {
      return InkWell(
        onTap: () => provider.emailController.clear(),
        child: const Icon(Icons.close, color: gBlackColor, size: 15),
      );
    } else {
      return Icon(Icons.check_circle, color: gPrimaryColor, size: 15.dp);
    }
  }

  // Widget emailField(AuthProvider auth) {
  //   return TextFormField(
  //     controller: auth.emailController,
  //
  //     keyboardType: TextInputType.emailAddress,
  //     autovalidateMode: AutovalidateMode.onUserInteraction,
  //     decoration: InputDecoration(
  //       prefixIcon: const Icon(Icons.mail_outline, color: newBlackColor),
  //       isDense: true,
  //       contentPadding: const EdgeInsets.symmetric(vertical: 16),
  //       hintText: "Email",
  //       suffixIcon: emailSuffixIcon(auth),
  //     ),
  //     style: LoginScreen().mainTextField(),
  //     validator: (value) {
  //       if (value == null || value.isEmpty) return 'Please enter your Email ID';
  //       final emailRegex = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");
  //       if (!emailRegex.hasMatch(value)) return 'Please enter a valid Email ID';
  //       return null;
  //     },
  //   );
  // }
  //
  // Widget emailSuffixIcon(AuthProvider auth) {
  //   final text = auth.emailController.text;
  //   final isValid = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$").hasMatch(text);
  //   if (text.isEmpty) return const SizedBox();
  //   return isValid
  //       ? const Icon(Icons.check_circle, color: gSecondaryColor)
  //       : InkWell(
  //     onTap: () => auth.emailController.clear(),
  //     child: const Icon(Icons.close, color: newBlackColor),
  //   );
  // }
  //
  // Widget passwordField(AuthProvider auth) {
  //   return TextFormField(
  //     controller: auth.passwordController,
  //     obscureText: !passwordVisible,
  //     keyboardType: TextInputType.visiblePassword,
  //     autovalidateMode: AutovalidateMode.onUserInteraction,
  //     decoration: InputDecoration(
  //       prefixIcon: const Icon(Icons.lock_outline, color: newBlackColor),
  //       isDense: true,
  //       contentPadding: const EdgeInsets.symmetric(vertical: 16),
  //       hintText: "Password",
  //       suffixIcon: IconButton(
  //         icon: Icon(
  //           passwordVisible ? Icons.visibility : Icons.visibility_off,
  //           color: mediumTextColor,
  //         ),
  //         onPressed: () => setState(() => passwordVisible = !passwordVisible),
  //       ),
  //     ),
  //     style: LoginScreen().mainTextField(),
  //     validator: (value) {
  //       if (value == null || value.isEmpty) return 'Please enter the Password';
  //       if (value.length < 6 || value.length > 20) {
  //         return 'Password must be 6 to 20 characters';
  //       }
  //       return null;
  //     },
  //   );
  // }
}

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import '../../controller/providers/auth_provider.dart';
// import '../../utils/common_screen_widget.dart';
// import '../../utils/constants.dart';
// import '../../widgets/widgets.dart';
// import '../../widgets/will_pop_widget.dart';
//
// class ShippingLogin extends StatefulWidget {
//   const ShippingLogin({Key? key}) : super(key: key);
//
//   @override
//   State<ShippingLogin> createState() => _ShippingLoginState();
// }
//
// class _ShippingLoginState extends State<ShippingLogin> {
//   final formKey = GlobalKey<FormState>();
//   late bool passwordVisibility;
//
//   @override
//   void initState() {
//     super.initState();
//     passwordVisibility = false;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopWidget(
//       child: Scaffold(
//         body: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Image(
//               image: const AssetImage("assets/images/Group 5022.png"),
//               fit: BoxFit.fill,
//               height: double.maxFinite,
//               width: 45.w,
//             ),
//             buildForm(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   buildForm() {
//     final auth = Provider.of<AuthProvider>(context);
//     return Form(
//       key: formKey,
//       child: Expanded(
//         child: SingleChildScrollView(
//           physics: const BouncingScrollPhysics(),
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Align(
//                   alignment: Alignment.topLeft,
//                   child: Image(
//                     image:
//                     const AssetImage("assets/images/logo.png"),
//                     height: 10.h,
//                   ),
//                 ),
//                 SizedBox(height: 3.h),
//                 Align(
//                   alignment: Alignment.topLeft,
//                   child: Text(
//                     "WELCOME TO",
//                     style: LoginScreen().welcomeText(),
//                   ),
//                 ),
//                 SizedBox(height: 1.h),
//                 Align(
//                   alignment: Alignment.topLeft,
//                   child: Text(
//                     "Shipping App",
//                     style: LoginScreen().doctorAppText(),
//                   ),
//                 ),
//                 SizedBox(height: 5.h),
//                 TextFormField(
//                   autovalidateMode: AutovalidateMode.onUserInteraction,
//                   controller: auth.emailController,
//                   cursorColor: newBlackColor,
//                   textAlignVertical: TextAlignVertical.center,
//                   validator: (value) {
//                     if (value!.isEmpty) {
//                       return 'Please enter your Email ID';
//                     } else if (!RegExp(
//                         r"^[a-zA-Z0-9.a-zA-Z0-9!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
//                         .hasMatch(value)) {
//                       return 'Please enter your valid Email ID';
//                     } else {
//                       return null;
//                     }
//                   },
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(
//                       Icons.mail_outline_sharp,
//                       color: newBlackColor,
//                       size: 12.dp,
//                     ),
//                     hintText: "   Email",
//                     hintStyle: LoginScreen().hintTextField(),
//                     suffixIcon: (!RegExp(
//                         r"^[a-zA-Z0-9.a-zA-Z0-9!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
//                         .hasMatch(auth.emailController.value.text))
//                         ? auth.emailController.text.isEmpty
//                         ? Container(
//                       width: 0,
//                     )
//                         : InkWell(
//                       onTap: () {
//                         auth.emailController.clear();
//                       },
//                       child: const Icon(
//                         Icons.close,
//                         color: newBlackColor,
//                         size: 15,
//                       ),
//                     )
//                         : Icon(
//                       Icons.check_circle,
//                       color: gSecondaryColor,
//                       size: 15.dp,
//                     ),
//                   ),
//                   style: LoginScreen().mainTextField(),
//                   textInputAction: TextInputAction.next,
//                   textAlign: TextAlign.start,
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//                 SizedBox(height: 5.h),
//                 TextFormField(
//                   autovalidateMode: AutovalidateMode.onUserInteraction,
//                   keyboardType: TextInputType.visiblePassword,
//                   cursorColor: newBlackColor,
//                   controller: auth.passwordController,
//                   obscureText: !passwordVisibility,
//                   textAlignVertical: TextAlignVertical.center,
//                   style: LoginScreen().mainTextField(),
//                   validator: (value) {
//                     if (value!.isEmpty) {
//                       return 'Please enter the Password';
//                     }
//                     if (!RegExp('[a-zA-Z]')
//                     // RegExp(
//                     //         r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{6,20}$')
//                         .hasMatch(value)) {
//                       return 'Password may contains alpha numeric';
//                     }
//                     if (value.length < 6 || value.length > 20) {
//                       return 'Password must me 6 to 20 characters';
//                     }
//                     if (!RegExp('[a-zA-Z]')
//                     // RegExp(
//                     //         r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{6,20}$')
//                         .hasMatch(value)) {
//                       return 'Password must contains \n '
//                           '1-symbol 1-alphabet 1-number';
//                     }
//                     return null;
//                   },
//                   onFieldSubmitted: (val) {
//                     formKey.currentState!.validate();
//                   },
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(
//                       Icons.lock_outline_sharp,
//                       color: newBlackColor,
//                       size: 12.dp,
//                     ),
//                     hintText: "   Password",
//                     hintStyle: LoginScreen().hintTextField(),
//                     suffixIcon: InkWell(
//                       onTap: () {
//                         setState(() {
//                           passwordVisibility = !passwordVisibility;
//                         });
//                       },
//                       child: Icon(
//                         passwordVisibility
//                             ? Icons.visibility_outlined
//                             : Icons.visibility_off_outlined,
//                         color: passwordVisibility
//                             ? gSecondaryColor
//                             : mediumTextColor,
//                         size: 15.dp,
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 1.h),
//                 // Align(
//                 //   alignment: Alignment.topRight,
//                 //   child: TextButton(
//                 //     onPressed: () {
//                 //       Navigator.of(context).push(MaterialPageRoute(
//                 //           builder: (ct) => const ForgotPassword()));
//                 //     },
//                 //     child: Text(
//                 //       'Forgot Password?',
//                 //       style: TextStyle(
//                 //         fontFamily: "GothamBook",
//                 //         color: gMainColor,
//                 //         fontSize: 8.sp,
//                 //       ),
//                 //     ),
//                 //   ),
//                 // ),
//                 SizedBox(height: 10.h),
//                 GestureDetector(
//                   onTap: (auth.isLoading)
//                       ? null
//                       : () {
//                     if (formKey.currentState!.validate()) {
//                       auth.buildLogin(context);
//                     }
//                   },
//                   child: Container(
//                     margin: EdgeInsets.symmetric(horizontal: 15.w),
//                     padding: EdgeInsets.symmetric(vertical: 2.h),
//                     decoration: BoxDecoration(
//                       color: gSecondaryColor,
//                       borderRadius: BorderRadius.circular(50),
//                     ),
//                     child: (auth.isLoading)
//                         ? buildThreeBounceIndicator(color: gWhiteColor)
//                         : Center(
//                       child: Text(
//                         'LOGIN',
//                         style: LoginScreen().buttonText(whiteTextColor),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
