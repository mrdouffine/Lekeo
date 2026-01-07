import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'package:provider/provider.dart';

import '../providers/authentication_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneNumberController = TextEditingController();
  Country? _selectedCountry;

  @override
  void dispose() {
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthenticationProvider>();
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 50),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 50),
                SizedBox(
                  height: 200,
                  width: 200,
                  child: Image.asset('assets/images/chatting.png'),
                ),
                const SizedBox(height: 20),
                Text(
                  'Lekeo',
                  style: GoogleFonts.openSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Add your phone number to verify',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.openSans(fontSize: 16),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _phoneNumberController,
                  maxLength: 10,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  onChanged: (value) {
                    setState(() {
                      // Update the phone number state
                    });
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Phone number',
                    hintStyle: GoogleFonts.openSans(
                        fontSize: 16, fontWeight: FontWeight.w500),
                    prefixIcon: Container(
                      padding: const EdgeInsets.fromLTRB(8.0, 12.0, 8.0, 12.0),
                      child: InkWell(
                        onTap: () {
                          showCountryPicker(
                            context: context,
                            showPhoneCode: true,
                            countryListTheme: CountryListThemeData(
                              bottomSheetHeight: 400,
                              textStyle: GoogleFonts.openSans(
                                  fontSize: 16, fontWeight: FontWeight.w500),
                              inputDecoration: InputDecoration(
                                hintText: 'Search',
                                hintStyle: GoogleFonts.openSans(
                                    fontSize: 16, fontWeight: FontWeight.w500),
                                prefixIcon: const Icon(Icons.search),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            onSelect: (Country country) {
                              setState(() {
                                _selectedCountry = country;
                              });
                            },
                          );
                        },
                        child: Text(
                          _selectedCountry != null
                              ? '${_selectedCountry!.flagEmoji} +${_selectedCountry!.phoneCode}'
                              : 'Select country',
                          style: GoogleFonts.openSans(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    suffixIcon: _phoneNumberController.text.length > 7
                        ? authProvider.isLoading
                        ? const Padding(
                      padding:  EdgeInsets.all(8.0),
                      child:  SpinKitCircle(
                        color: Colors.green,
                        size: 20.0,
                      ),
                    )
                        : InkWell(
                      onTap: () {
                        if (_selectedCountry != null) {
                          authProvider.signInWithPhoneNumber(
                              phoneNumber:
                              '+${_selectedCountry!.phoneCode}${_phoneNumberController.text}',
                              context: context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a country.'),
                            ),
                          );
                        }
                      },
                      child: Container(
                        height: 30,
                        width: 30,
                        margin: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.done,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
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
}