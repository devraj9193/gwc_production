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
}