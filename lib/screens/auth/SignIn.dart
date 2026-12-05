import '../../brand/care360_entry.dart';
import '../../retrofit/care360_connection_error.dart';
import '../../retrofit/apis.dart';
import 'dart:core';
import 'package:doctro/chat/pages/chat_page.dart';
import 'package:doctro/chat/providers/auth_provider.dart';
import 'package:doctro/main.dart';
import 'package:doctro/model/login.dart';
import 'package:doctro/model/otp_verify.dart';
import 'package:doctro/model/setting.dart';
import 'package:doctro/retrofit/api_header.dart';
import 'package:doctro/retrofit/base_model.dart';
import 'package:doctro/retrofit/network_api.dart';
import 'package:doctro/constant/app_string.dart';
import 'package:doctro/constant/color_constant.dart';
import 'package:doctro/constant/common_function.dart';
import 'package:doctro/constant/prefConstatnt.dart';
import 'package:doctro/constant/preferences.dart';
import 'package:doctro/localization/localization_constant.dart';
import 'package:doctro/retrofit/server_error.dart';
import 'package:doctro/screens/auth/phoneverification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'dart:io' show Platform;

class SignIn extends StatefulWidget {
  @override
  _SignInState createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  //Set Height/Width Using MediaQuery
  late double width;
  late double height;

  //Set Open Drawer
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();

  // Sign In TextInput Controller //
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  // Set Password Visibility //
  bool _isHidden = true;
  bool _loginInProgress = false;

  String? deviceToken;

  late AuthProvider authProvider;

  //set verify validation //
  int? verify;

  String messageImage = '';
  String messageName = '';
  String messageId = '';
  String token = '';
  String userToken = '';

  bool _loginAsProvider = false;

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) {
      SharedPreferenceHelper.setString(Preferences.device_platform, "Android");
    }
    settingRequest();

    var initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    var initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    flutterLocalNotificationsPlugin.initialize(settings: initializationSettings, onDidReceiveNotificationResponse: onSelectNotification);
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;
      Map<String, dynamic> dataValue = message.data;
      String screen = dataValue['screen'].toString();
      messageImage = dataValue['userImage'].toString();
      messageName = dataValue['userName'].toString();
      messageId = dataValue['userId'].toString();
      userToken = dataValue['userToken'].toString();

      if (notification != null && android != null) {
        flutterLocalNotificationsPlugin.show(
            id: notification.hashCode,
            title: notification.title,
            body: notification.body,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                channel.id,
                channel.name,
                icon: "@mipmap/ic_launcher",
              ),
            ),
            payload: screen);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;
      if (notification != null && android != null) {
        Navigator.of(navigatorKey.currentContext!).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ChatPage(
              peerId: messageId,
              peerAvatar: messageImage,
              peerNickname: messageName,
              token: userToken,
              isNavigate: '',
            ),
          ),
        );
      }
    });
  }

  onSelectNotification(payload) {
    if (payload == "screen") {
      if (messageId.isNotEmpty && messageName.isNotEmpty && messageImage.isNotEmpty) {
        if (SharedPreferenceHelper.getBoolean(Preferences.is_logged_in) == true) {
          Navigator.of(navigatorKey.currentContext!).pushReplacement(
            MaterialPageRoute(
              builder: (context) => ChatPage(
                peerId: messageId,
                peerAvatar: messageImage,
                peerNickname: messageName,
                token: userToken,
                isNavigate: '',
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    authProvider = Provider.of<AuthProvider>(context);

    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;

    return Care360AuthShell(
      professional: true,
      child: Form(
        key: _formkey,
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          if (Care360ConnectionError.isOfflinePreview(Apis.baseUrl))
            Container(
              margin: const EdgeInsets.fromLTRB(20, 6, 20, 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4DE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'OFFLINE DESIGN TEST — This APK cannot sign in or access '
                'Care360 services. A connected test build is required.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF5D4300),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),


                                  Text(
                                    getTranslated(context, AppString.login_heading).toString(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 28, height: 1.2, fontWeight: FontWeight.w800, color: Color(0xFF123E4D)),
                                  ),
                                  Text(
                                    getTranslated(context, AppString.login_to_your_account).toString(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF526F77)),
                                  ),
                                  SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 24),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: cardColor,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: GestureDetector(
                                              onTap: _loginInProgress ? null : () {
                                                if (_loginAsProvider) {
                                                  setState(() {
                                                    _loginAsProvider = false;
                                                  });
                                                }
                                              },
                                              child: Container(
                                                constraints: const BoxConstraints(minHeight: 48),
                                                padding: const EdgeInsets.symmetric(vertical: 8),
                                                decoration: BoxDecoration(
                                                  color: _loginAsProvider ? Colors.transparent : loginButton,
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  'Doctor',
                                                  style: TextStyle(
                                                    fontSize: width * 0.038,
                                                    color: _loginAsProvider ? hintColor : Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 6),
                                          Expanded(
                                            child: GestureDetector(
                                              onTap: _loginInProgress ? null : () {
                                                if (!_loginAsProvider) {
                                                  setState(() {
                                                    _loginAsProvider = true;
                                                  });
                                                }
                                              },
                                              child: Container(
                                                constraints: const BoxConstraints(minHeight: 48),
                                                padding: const EdgeInsets.symmetric(vertical: 8),
                                                decoration: BoxDecoration(
                                                  color: _loginAsProvider ? loginButton : Colors.transparent,
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  getTranslated(context, AppString.auth_tab_other_providers).toString(),
                                                  textAlign: TextAlign.center,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: width * 0.038,
                                                    color: _loginAsProvider ? Colors.white : hintColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 25),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 15,
                                      ),
                                      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(10)),
                                      child: TextFormField(
                                        key: const Key('care360-plus-signin-email'),
                                        controller: email,
                                        readOnly: _loginInProgress,
                                        keyboardType: TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const [AutofillHints.username, AutofillHints.email],
                                        autocorrect: false,
                                        textCapitalization: TextCapitalization.none,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: hintColor,
                                        ),
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          labelText: getTranslated(context, AppString.login_email_hint).toString(),
                                          hintText: 'name@example.com',
                                          prefixIcon: const Icon(Icons.mail_outline_rounded, color: Color(0xFF087D76)),
                                          hintStyle: TextStyle(
                                            fontSize: 14,
                                            color: hintColor,
                                          ),
                                        ),
                                        validator: (String? value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return getTranslated(context, AppString.please_enter_email).toString();
                                          }
                                          if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+
                                            return getTranslated(context, AppString.please_enter_valid_email).toString();
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 25),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 15,
                                      ),
                                      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(10)),
                                      child: TextFormField(
                                        key: const Key('care360-plus-signin-password'),
                                        controller: password,
                                        readOnly: _loginInProgress,
                                        keyboardType: TextInputType.visiblePassword,
                                        textInputAction: TextInputAction.done,
                                        autofillHints: const [AutofillHints.password],
                                        autocorrect: false,
                                        enableSuggestions: false,
                                        onFieldSubmitted: (_) {
                                          if (_loginInProgress || Care360ConnectionError.isOfflinePreview(Apis.baseUrl)) return;
                                          if (_formkey.currentState?.validate() == true) callApiForLogin();
                                        },
                                        style: TextStyle(fontSize: 16, color: hintColor),
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          labelText: getTranslated(context, AppString.login_password_hint).toString(),
                                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF087D76)),
                                          hintStyle: TextStyle(fontSize: 14, color: hintColor),
                                          suffixIcon: IconButton(
                                            tooltip: _isHidden ? 'Show password' : 'Hide password',
                                            icon: Icon(
                                              _isHidden ? Icons.visibility : Icons.visibility_off,
                                              color: passwordVisibility,
                                            ),
                                            onPressed: _loginInProgress ? null : () {
                                              setState(() {
                                                _isHidden = !_isHidden;
                                              });
                                            },
                                          ),
                                        ),
                                        obscureText: _isHidden,
                                        validator: (String? value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return getTranslated(context, AppString.please_enter_password).toString();
                                          } else if (value.length < 6) {
                                            return getTranslated(context, AppString.please_enter_valid_password).toString();
                                          }
                                          return null;
                                        },
                                        onSaved: (String? name) {},
                                      ),
                                    ),
                                  ),
                                  Container(
                                    margin: EdgeInsets.symmetric(horizontal: 30),
                                    width: width * 1.0,
                                    constraints: const BoxConstraints(minHeight: 52),
                                    child: ElevatedButton(
                                      child: _loginInProgress ? const SizedBox(width: 22, height: 22,
                                        child: CircularProgressIndicator(strokeWidth: 2.5)) : Text(
                                        getTranslated(context, AppString.login_button).toString(),
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                        textAlign: TextAlign.center,
                                      ),
                                      onPressed: (Care360ConnectionError.isOfflinePreview(Apis.baseUrl) || _loginInProgress) ? null : () {
                                        if (_formkey.currentState?.validate() == true) {
                                          callApiForLogin();
                                        }
                                      },
                                    ),
                                  ),
                                  TextButton(
                                    child: Text(
                                      getTranslated(context, AppString.login_forgot_password).toString(),
                                      style: TextStyle(fontSize: width * 0.042, color: ForgotPasswordScreen),
                                      textAlign: TextAlign.center,
                                    ),
                                    onPressed: _loginInProgress ? null : () {
                                      Navigator.pushNamed(context, 'ForgotPasswordScreen');
                                    },
                                  ),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        child: Text(
                                          getTranslated(context, AppString.login_dont_have_account).toString(),
                                          style: TextStyle(fontSize: width * 0.04, color: subheading),
                                        ),
                                      ),
                                      TextButton(
                                        child: Text(
                                          getTranslated(context, AppString.login_sign_up).toString(),
                                          style: TextStyle(fontSize: width * 0.04, color: loginButton, fontWeight: FontWeight.bold),
                                        ),
                                        onPressed: _loginInProgress ? null : () {
                                          Navigator.pushNamed(context, 'signup');
                                        },
                                      )
                                    ],
                                  )
                                
        ].map((child) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: child)).toList()),
      ),
    );
  }

  Future<BaseModel<Login>> callApiForLogin() async {
    if (_loginInProgress) return BaseModel<Login>();
    setState(() => _loginInProgress = true);
    final loginAsProvider = _loginAsProvider;
    final loginEmail = email.text.trim();
    FocusScope.of(context).unfocus();
    Map<String, dynamic> body = {"email": loginEmail, "password": password.text, "device_token": SharedPreferenceHelper.getString(Preferences.device_token)};

    // Do not persist an unverified clinician identity before Laravel accepts
    // the login. Never store the clinician password in app preferences.

    Login response;

    try {
      if (loginAsProvider) {
        response = await RestClient(RetroApi().dioData()).providerLoginRequest(body);
      } else {
        response = await RestClient(RetroApi().dioData()).loginRequest(body);
      }
      if (!mounted) return BaseModel<Login>()..data = response;

      if (response.success == true) {
        final issuedToken = response.data?.token?.trim();
        if (issuedToken == null || issuedToken.isEmpty ||
            issuedToken == 'N_A' || issuedToken == 'null') {
          throw StateError('Missing secure session token');
        }
        await SharedPreferenceHelper.setString(Preferences.auth_token, issuedToken);
        await SharedPreferenceHelper.setString(Preferences.user_email, loginEmail);
        if (!mounted) return BaseModel()..data = response;
        await SharedPreferenceHelper.setString(Preferences.name, response.data!.name ?? '');
        await SharedPreferenceHelper.setString(Preferences.phone_no, response.data!.phone ?? '');
        await SharedPreferenceHelper.setString(Preferences.email, response.data!.email ?? loginEmail);
        await SharedPreferenceHelper.setString(Preferences.image, response.data!.image ?? '');
        await SharedPreferenceHelper.setString(Preferences.user_role, loginAsProvider ? 'provider' : 'doctor');
        await SharedPreferenceHelper.setInt(Preferences.is_filled, response.data!.isFilled ?? 0);
        if (response.data!.approvalStatus != null) {
          await SharedPreferenceHelper.setString(Preferences.approval_status, response.data!.approvalStatus!);
        }

        if (response.data!.subscriptionStatus == null) {
          await SharedPreferenceHelper.setInt(Preferences.subscription_status, -1);
        } else {
          await SharedPreferenceHelper.setInt(Preferences.subscription_status, response.data!.subscriptionStatus!);
        }
        await SharedPreferenceHelper.setString(
            Preferences.chat_profile, response.data!.fullImage ?? '');
        await SharedPreferenceHelper.setString(
            Preferences.user_name, response.data!.name ?? '');
        await SharedPreferenceHelper.setString(
            Preferences.doctorId, response.data!.id.toString());

        // Mark login complete only after role, profile and appointment identity
        // are persisted. This prevents a partially initialized session.
        await SharedPreferenceHelper.setBoolean(Preferences.is_logged_in, true);

        // Only backend-issued Firebase custom tokens may grant clinician chat.
        // Reusing the professional password to create a Firebase identity could
        // misidentify Providers as Doctors and bypass correct account linkage.
        final fbToken = response.data!.firebaseCustomToken;
        bool fbSignedIn = false;
        if (fbToken != null && fbToken.isNotEmpty) {
          try {
            fbSignedIn = await authProvider.signInWithCustomToken(
              customToken: fbToken,
              doctorAppId: response.data!.id.toString(),
              nickname: response.data!.name ?? '',
              photoUrl: response.data!.fullImage ?? '',
              userType: loginAsProvider ? 'provider' : 'doctor',
            );
          } catch (_) {}
        }
        if (!fbSignedIn) {
          // Keep clinical REST login available, but fail chat closed if the
          // backend custom token is absent/invalid. Never reuse passwords.
          try {
            await authProvider.handleSignOut();
          } catch (_) {
            // Chat stays unavailable until an authenticated Firebase session
            // can be established; do not synthesize a new account.
          }
        }
        if (!mounted) return BaseModel()..data = response;
        Navigator.pushReplacementNamed(context, 'loginHome');
        Fluttertoast.showToast(
          msg: response.msg ?? 'Signed in.',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      } else {
        if (response.data != null && response.data!.verify == 0) {
          final data = OtpData(otp: response.data!.otp, id: response.data!.id);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PhoneVerificationScreen(data: data)),
          );
        } else {
          Fluttertoast.showToast(
            msg: response.msg ?? 'Sign-in was unsuccessful.',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(Care360ConnectionError.describe(error, apiBaseUrl: Apis.baseUrl)),
        ));
      }
      return BaseModel()..setException(ServerError.withError(error: error));
    } finally {
      if (mounted) setState(() => _loginInProgress = false);
    }
    return BaseModel()..data = response;
  }

  Future<BaseModel<Setting>> settingRequest() async {
    Setting response;

    try {
      response = await RestClient(RetroApi().dioData()).settingRequest();

      if (SharedPreferenceHelper.getBoolean(Preferences.is_logged_in) == true) {
        if (response.data!.stripePublicKey != null) {
          SharedPreferenceHelper.setString(Preferences.stripPublicKey, response.data!.stripePublicKey!);
        }

        if (response.data!.flutterwaveKey != null) {
          SharedPreferenceHelper.setString(Preferences.flutterWave_key, response.data!.flutterwaveKey!);
        }

        if (response.data!.paystackPublicKey != null) {
          SharedPreferenceHelper.setString(Preferences.payStack_public_key, response.data!.paystackPublicKey!);
        }

        if (response.data!.razorKey != null) {
          SharedPreferenceHelper.setString(Preferences.razor_key, response.data!.razorKey!);
        }

        if (response.data!.paypalProducationKey != null) {
          SharedPreferenceHelper.setString(Preferences.payPal_production_key, response.data!.paypalProducationKey!);
        }

        if (response.data!.paypalSandboxKey != null) {
          SharedPreferenceHelper.setString(Preferences.payPal_sandbox_key, response.data!.paypalSandboxKey!);
        }

        if (response.data!.paypalClientId != null) {
          SharedPreferenceHelper.setString(Preferences.paypal_client_key, response.data!.paypalClientId!);
        }

        if (response.data!.currencySymbol != null) {
          SharedPreferenceHelper.setString(Preferences.currency_symbol, response.data!.currencySymbol!);
        }

        if (response.data!.currencyCode != null) {
          SharedPreferenceHelper.setString(Preferences.currency_code, response.data!.currencyCode!);
        }

        if (response.data!.doctorAppId != null) {
          setState(() {
            SharedPreferenceHelper.setString(Preferences.doctorAppId, response.data!.doctorAppId!);
          });
        }
      } else {
        if (response.data!.currencySymbol != null) {
          SharedPreferenceHelper.setString(Preferences.currency_symbol, response.data!.currencySymbol!);
        }

        if (response.data!.currencyCode != null) {
          SharedPreferenceHelper.setString(Preferences.currency_code, response.data!.currencyCode!);
        }

        if (response.data!.doctorAppId != null) {
          setState(() {
            SharedPreferenceHelper.setString(Preferences.doctorAppId, response.data!.doctorAppId!);
          });
        }

        if (response.data!.doctorAppId != null) {
          getOneSingleToken(SharedPreferenceHelper.getString(Preferences.doctorAppId));
        }
      }
    } catch (error, stacktrace) {
      print("Exception occur: $error stackTrace: $stacktrace");
      return BaseModel()..setException(ServerError.withError(error: error));
    }
    return BaseModel()..data = response;
  }

  getOneSingleToken(appId) async {
    OneSignal.Debug.setLogLevel(OSLogLevel.info);

    OneSignal.initialize(appId);
    if (kDebugMode) {
      print("OneSignal App ID: " + appId);
    }
    OneSignal.Notifications.addPermissionObserver((state) {
      print("Has permission " + state.toString());
    });
    print("Permission ${OneSignal.Notifications.permission}");
    Platform.isIOS
        ? OneSignal.Notifications.permission == false &&
                SharedPreferenceHelper.getBoolean(Preferences.notificationPermissionDialog) == false
            ? OneSignal.Notifications.requestPermission(true)
            : null
        : null;
    Platform.isAndroid ? OneSignal.Notifications.requestPermission(true) : null;
    if (kDebugMode) {
      print("OneSignal ID : ${OneSignal.User.pushSubscription.id}");
    }
    OneSignal.Debug.setAlertLevel(OSLogLevel.none);

    if (SharedPreferenceHelper.getString(Preferences.device_token) == "" ||
        SharedPreferenceHelper.getString(Preferences.device_token) == "N_A") {
      if (OneSignal.User.pushSubscription.id != null) {
        SharedPreferenceHelper.setString(Preferences.device_token, OneSignal.User.pushSubscription.id.toString());
      } else {
        // getOneSingleToken(appId);
        SharedPreferenceHelper.setString(Preferences.device_token, '');
      }
    }
  }
}

).hasMatch(value.trim())) {
                                            return getTranslated(context, AppString.please_enter_valid_email).toString();
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 25),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 15,
                                      ),
                                      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(10)),
                                      child: TextFormField(
                                        key: const Key('care360-plus-signin-password'),
                                        controller: password,
                                        readOnly: _loginInProgress,
                                        keyboardType: TextInputType.visiblePassword,
                                        textInputAction: TextInputAction.done,
                                        autofillHints: const [AutofillHints.password],
                                        autocorrect: false,
                                        enableSuggestions: false,
                                        onFieldSubmitted: (_) {
                                          if (_loginInProgress || Care360ConnectionError.isOfflinePreview(Apis.baseUrl)) return;
                                          if (_formkey.currentState?.validate() == true) callApiForLogin();
                                        },
                                        style: TextStyle(fontSize: 16, color: hintColor),
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          labelText: getTranslated(context, AppString.login_password_hint).toString(),
                                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF087D76)),
                                          hintStyle: TextStyle(fontSize: 14, color: hintColor),
                                          suffixIcon: IconButton(
                                            tooltip: _isHidden ? 'Show password' : 'Hide password',
                                            icon: Icon(
                                              _isHidden ? Icons.visibility : Icons.visibility_off,
                                              color: passwordVisibility,
                                            ),
                                            onPressed: _loginInProgress ? null : () {
                                              setState(() {
                                                _isHidden = !_isHidden;
                                              });
                                            },
                                          ),
                                        ),
                                        obscureText: _isHidden,
                                        validator: (String? value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return getTranslated(context, AppString.please_enter_password).toString();
                                          } else if (value.length < 6) {
                                            return getTranslated(context, AppString.please_enter_valid_password).toString();
                                          }
                                          return null;
                                        },
                                        onSaved: (String? name) {},
                                      ),
                                    ),
                                  ),
                                  Container(
                                    margin: EdgeInsets.symmetric(horizontal: 30),
                                    width: width * 1.0,
                                    height: height * 0.07,
                                    child: ElevatedButton(
                                      child: Text(
                                        getTranslated(context, AppString.login_button).toString(),
                                        style: TextStyle(fontSize: width * 0.045),
                                        textAlign: TextAlign.center,
                                      ),
                                      onPressed: (Care360ConnectionError.isOfflinePreview(Apis.baseUrl) || _loginInProgress) ? null : () {
                                        if (_formkey.currentState!.validate()) {
                                          callApiForLogin();
                                        }
                                      },
                                    ),
                                  ),
                                  TextButton(
                                    child: Text(
                                      getTranslated(context, AppString.login_forgot_password).toString(),
                                      style: TextStyle(fontSize: width * 0.042, color: ForgotPasswordScreen),
                                      textAlign: TextAlign.center,
                                    ),
                                    onPressed: _loginInProgress ? null : () {
                                      Navigator.pushNamed(context, 'ForgotPasswordScreen');
                                    },
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        child: Text(
                                          getTranslated(context, AppString.login_dont_have_account).toString(),
                                          style: TextStyle(fontSize: width * 0.04, color: subheading),
                                        ),
                                      ),
                                      TextButton(
                                        child: Text(
                                          getTranslated(context, AppString.login_sign_up).toString(),
                                          style: TextStyle(fontSize: width * 0.04, color: loginButton, fontWeight: FontWeight.bold),
                                        ),
                                        onPressed: _loginInProgress ? null : () {
                                          Navigator.pushNamed(context, 'signup');
                                        },
                                      )
                                    ],
                                  )
                                
        ].map((child) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: child)).toList()),
      ),
    );
  }

  Future<BaseModel<Login>> callApiForLogin() async {
    if (_loginInProgress) return BaseModel<Login>();
    setState(() => _loginInProgress = true);
    Map<String, dynamic> body = {"email": email.text, "password": password.text, "device_token": SharedPreferenceHelper.getString(Preferences.device_token)};

    // Do not persist an unverified clinician identity before Laravel accepts
    // the login. Never store the clinician password in app preferences.

    Login response;

    try {
      CommonFunction.onLoading(context);
      if (_loginAsProvider) {
        response = await RestClient(RetroApi().dioData()).providerLoginRequest(body);
      } else {
        response = await RestClient(RetroApi().dioData()).loginRequest(body);
      }
      CommonFunction.hideDialog(context);

      if (response.success == true) {
        final issuedToken = response.data?.token?.trim();
        if (issuedToken == null || issuedToken.isEmpty ||
            issuedToken == 'N_A' || issuedToken == 'null') {
          throw StateError('Missing secure session token');
        }
        await SharedPreferenceHelper.setString(Preferences.auth_token, issuedToken);
        await SharedPreferenceHelper.setString(Preferences.user_email, email.text);
        if (!mounted) return BaseModel()..data = response;
        await SharedPreferenceHelper.setString(Preferences.name, response.data!.name ?? '');
        await SharedPreferenceHelper.setString(Preferences.phone_no, response.data!.phone ?? '');
        await SharedPreferenceHelper.setString(Preferences.email, response.data!.email ?? email.text);
        await SharedPreferenceHelper.setString(Preferences.image, response.data!.image ?? '');
        await SharedPreferenceHelper.setString(Preferences.user_role, _loginAsProvider ? 'provider' : 'doctor');
        await SharedPreferenceHelper.setInt(Preferences.is_filled, response.data!.isFilled ?? 0);
        if (response.data!.approvalStatus != null) {
          await SharedPreferenceHelper.setString(Preferences.approval_status, response.data!.approvalStatus!);
        }

        if (response.data!.subscriptionStatus == null) {
          await SharedPreferenceHelper.setInt(Preferences.subscription_status, -1);
        } else {
          await SharedPreferenceHelper.setInt(Preferences.subscription_status, response.data!.subscriptionStatus!);
        }
        await SharedPreferenceHelper.setString(
            Preferences.chat_profile, response.data!.fullImage ?? '');
        await SharedPreferenceHelper.setString(
            Preferences.user_name, response.data!.name ?? '');
        await SharedPreferenceHelper.setString(
            Preferences.doctorId, response.data!.id.toString());

        // Mark login complete only after role, profile and appointment identity
        // are persisted. This prevents a partially initialized session.
        await SharedPreferenceHelper.setBoolean(Preferences.is_logged_in, true);

        // Only backend-issued Firebase custom tokens may grant clinician chat.
        // Reusing the professional password to create a Firebase identity could
        // misidentify Providers as Doctors and bypass correct account linkage.
        final fbToken = response.data!.firebaseCustomToken;
        bool fbSignedIn = false;
        if (fbToken != null && fbToken.isNotEmpty) {
          try {
            fbSignedIn = await authProvider.signInWithCustomToken(
              customToken: fbToken,
              doctorAppId: response.data!.id.toString(),
              nickname: response.data!.name ?? '',
              photoUrl: response.data!.fullImage ?? '',
              userType: _loginAsProvider ? 'provider' : 'doctor',
            );
          } catch (_) {}
        }
        if (!fbSignedIn) {
          // Keep clinical REST login available, but fail chat closed if the
          // backend custom token is absent/invalid. Never reuse passwords.
          try {
            await authProvider.handleSignOut();
          } catch (_) {
            // Chat stays unavailable until an authenticated Firebase session
            // can be established; do not synthesize a new account.
          }
        }
        if (!mounted) return BaseModel()..data = response;
        Navigator.pushReplacementNamed(context, 'loginHome');
        Fluttertoast.showToast(
          msg: response.msg ?? 'Signed in.',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      } else {
        if (response.data != null && response.data!.verify == 0) {
          final data = OtpData(otp: response.data!.otp, id: response.data!.id);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PhoneVerificationScreen(data: data)),
          );
        } else {
          Fluttertoast.showToast(
            msg: response.msg!,
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      }
    } catch (error) {
      if (mounted) {
        CommonFunction.hideDialog(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(Care360ConnectionError.describe(error, apiBaseUrl: Apis.baseUrl)),
        ));
      }
      return BaseModel()..setException(ServerError.withError(error: error));
    } finally {
      if (mounted) setState(() => _loginInProgress = false);
    }
    return BaseModel()..data = response;
  }

  Future<BaseModel<Setting>> settingRequest() async {
    Setting response;

    try {
      response = await RestClient(RetroApi().dioData()).settingRequest();

      if (SharedPreferenceHelper.getBoolean(Preferences.is_logged_in) == true) {
        if (response.data!.stripePublicKey != null) {
          SharedPreferenceHelper.setString(Preferences.stripPublicKey, response.data!.stripePublicKey!);
        }

        if (response.data!.flutterwaveKey != null) {
          SharedPreferenceHelper.setString(Preferences.flutterWave_key, response.data!.flutterwaveKey!);
        }

        if (response.data!.paystackPublicKey != null) {
          SharedPreferenceHelper.setString(Preferences.payStack_public_key, response.data!.paystackPublicKey!);
        }

        if (response.data!.razorKey != null) {
          SharedPreferenceHelper.setString(Preferences.razor_key, response.data!.razorKey!);
        }

        if (response.data!.paypalProducationKey != null) {
          SharedPreferenceHelper.setString(Preferences.payPal_production_key, response.data!.paypalProducationKey!);
        }

        if (response.data!.paypalSandboxKey != null) {
          SharedPreferenceHelper.setString(Preferences.payPal_sandbox_key, response.data!.paypalSandboxKey!);
        }

        if (response.data!.paypalClientId != null) {
          SharedPreferenceHelper.setString(Preferences.paypal_client_key, response.data!.paypalClientId!);
        }

        if (response.data!.currencySymbol != null) {
          SharedPreferenceHelper.setString(Preferences.currency_symbol, response.data!.currencySymbol!);
        }

        if (response.data!.currencyCode != null) {
          SharedPreferenceHelper.setString(Preferences.currency_code, response.data!.currencyCode!);
        }

        if (response.data!.doctorAppId != null) {
          setState(() {
            SharedPreferenceHelper.setString(Preferences.doctorAppId, response.data!.doctorAppId!);
          });
        }
      } else {
        if (response.data!.currencySymbol != null) {
          SharedPreferenceHelper.setString(Preferences.currency_symbol, response.data!.currencySymbol!);
        }

        if (response.data!.currencyCode != null) {
          SharedPreferenceHelper.setString(Preferences.currency_code, response.data!.currencyCode!);
        }

        if (response.data!.doctorAppId != null) {
          setState(() {
            SharedPreferenceHelper.setString(Preferences.doctorAppId, response.data!.doctorAppId!);
          });
        }

        if (response.data!.doctorAppId != null) {
          getOneSingleToken(SharedPreferenceHelper.getString(Preferences.doctorAppId));
        }
      }
    } catch (error, stacktrace) {
      print("Exception occur: $error stackTrace: $stacktrace");
      return BaseModel()..setException(ServerError.withError(error: error));
    }
    return BaseModel()..data = response;
  }

  getOneSingleToken(appId) async {
    OneSignal.Debug.setLogLevel(OSLogLevel.info);

    OneSignal.initialize(appId);
    if (kDebugMode) {
      print("OneSignal App ID: " + appId);
    }
    OneSignal.Notifications.addPermissionObserver((state) {
      print("Has permission " + state.toString());
    });
    print("Permission ${OneSignal.Notifications.permission}");
    Platform.isIOS
        ? OneSignal.Notifications.permission == false &&
                SharedPreferenceHelper.getBoolean(Preferences.notificationPermissionDialog) == false
            ? OneSignal.Notifications.requestPermission(true)
            : null
        : null;
    Platform.isAndroid ? OneSignal.Notifications.requestPermission(true) : null;
    if (kDebugMode) {
      print("OneSignal ID : ${OneSignal.User.pushSubscription.id}");
    }
    OneSignal.Debug.setAlertLevel(OSLogLevel.none);

    if (SharedPreferenceHelper.getString(Preferences.device_token) == "" ||
        SharedPreferenceHelper.getString(Preferences.device_token) == "N_A") {
      if (OneSignal.User.pushSubscription.id != null) {
        SharedPreferenceHelper.setString(Preferences.device_token, OneSignal.User.pushSubscription.id.toString());
      } else {
        // getOneSingleToken(appId);
        SharedPreferenceHelper.setString(Preferences.device_token, '');
      }
    }
  }
}

