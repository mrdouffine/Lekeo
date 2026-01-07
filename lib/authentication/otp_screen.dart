import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/authentication_provider.dart';

class OTPScreen extends StatefulWidget {
  const OTPScreen({super.key});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final controller = TextEditingController();
  final focusNode = FocusNode();
  String? otpCode;

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get the arguments
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final phoneNumber = args[Constants.phoneNumber] as String;
    final verificationId = args[Constants.verificationId] as String;
    final authProvider = context.watch<AuthenticationProvider>();

    final defaultPinTheme = PinTheme(
      width: 56,
      height: 60,
      textStyle: GoogleFonts.openSans(
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.shade200,
        border: Border.all(
          color: Colors.transparent,
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              children: [
                const SizedBox(height: 50),
                Text(
                  'OTP Verification',
                  style: GoogleFonts.openSans(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 50),
                Text(
                  'Enter the 6 digit code sent to the number',
                  style: GoogleFonts.openSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  phoneNumber,
                  style: GoogleFonts.openSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 50),
                SizedBox(
                  height: 68,
                  child: Pinput(
                    length: 6,
                    controller: controller,
                    focusNode: focusNode,
                    defaultPinTheme: defaultPinTheme,
                    onCompleted: (pin) {
                      setState(() {
                        otpCode = pin;
                      });
                      // Verify OTP code
                      verifyOtpCode(
                        context: context,
                        verificationId: verificationId,
                        otpCode: otpCode!,
                        onSuccess: () {
                          // Code à exécuter en cas de succès
                        },
                      );
                    },
                    focusedPinTheme: defaultPinTheme.copyWith(
                      height: 68,
                      width: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade200,
                        border: Border.all(
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                    errorPinTheme: defaultPinTheme.copyWith(
                      height: 68,
                      width: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.green.shade200,
                        border: Border.all(
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                authProvider.isLoading
                    ? const CircularProgressIndicator()
                    : const SizedBox.shrink(),
                authProvider.isSuccessful
                    ? Container(
                  height: 50,
                  width: 50,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.done,
                    color: Colors.white,
                    size: 30,
                  ),
                )
                    : const SizedBox.shrink(),
                authProvider.isLoading
                    ? const SizedBox.shrink()
                    : Text(
                  'Didn\'t receive the code?',
                  style: GoogleFonts.openSans(fontSize: 16),
                ),
                const SizedBox(height: 10),
                authProvider.isLoading
                    ? const SizedBox.shrink()
                    : TextButton(
                  onPressed: () {
                    // TODO: Resend OTP code
                  },
                  child: Text(
                    'Resend the code',
                    style: GoogleFonts.openSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> verifyOtpCode({
    required String otpCode,
    required BuildContext context,
    required String verificationId,
    required VoidCallback onSuccess,
  }) async {
    final authProvider = context.read<AuthenticationProvider>();
    await authProvider.verifyOtpCode(
      otpCode: otpCode,
      context: context,
      verificationId: verificationId,
      onSuccess: () async {
        // 1. Check if user exists in Firebase
        bool userExists = await authProvider.checkUserExists(Constants.phoneNumber);

        if (userExists) {
          // 2. If user exists, navigate to home screen
          //* Get user information from Firestore
          await authProvider.getUserDataFromFireStore();
          //* Save user information to provider / shared preferences
          await authProvider.saveUserDataToSharedPreferences();
          //* Navigate to home screen
          navigate(userExists: true);
        } else {
          // 3. If user doesn't exist, navigate to register screen
          navigate(userExists: false);
        }
      },
    );
  }

  void navigate({required bool userExists}) {
    if (userExists) {
      // Navigate to home and remove all previous routes
      Navigator.pushNamedAndRemoveUntil(
        context,
        Constants.homeScreen,
            (route) => false,
      );
    } else {
      // Navigate to user information screen
      Navigator.pushNamed(
        context,
        Constants.userInformationScreen,
      );
    }
  }
}