import '../../payments/care360_paystack_client.dart';
import '../../payments/pending_paystack_subscription.dart';
import 'dart:convert';
import 'package:doctro/constant/app_string.dart';
import 'package:doctro/constant/color_constant.dart';
import 'package:doctro/localization/localization_constant.dart';
import 'package:doctro/model/setting.dart';
import 'package:doctro/retrofit/api_header.dart';
import 'package:doctro/retrofit/apis.dart';
import 'package:doctro/retrofit/base_model.dart';
import 'package:doctro/retrofit/server_error.dart';
import 'package:doctro/screens/paymentScreen/StripePayment.dart';
import 'package:doctro/retrofit/network_api.dart';
import 'package:doctro/constant/prefConstatnt.dart';
import 'package:doctro/constant/preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:paystack_flutter_sdk/paystack_flutter_sdk.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:flutterwave_standard/flutterwave.dart';

import '../../model/purchaseSubscription.dart';
import 'paypal/paypal_payment.dart';

enum SingingCharacter { PayPal, RazorPay, Stripe, FlutterWave, PayStack, COD }

class PaymentGatewayScreen extends StatefulWidget {
  //Get Data
  final String? plan;
  final int? value;
  final int? id;
  final String? name;

  PaymentGatewayScreen({this.plan, this.value, this.id, this.name});

  @override
  _PaymentGatewayScreenState createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  SingingCharacter? _character;

  //All Payment Token Get
  String? aPaymentToken = "";

  //check payment status 0 or 1
  int? cod;
  int? stripe;
  int? payPal;
  int? razor;
  int? flutterWave;
  int? payStack;

  //payment type split
  late var str;
  var parts;
  var startPart;
  var paymentType;

  //decode pass id
  String? plan;
  int? value;
  int? id;

  /// settings parameter ///
  String? businessName;
  String? email;
  String? phone;
  String? stripePublicKey;
  String? paypalSandboxKey;
  String? paypalProductionKey;
  String? razorKey;
  String? flutterWaveKey;
  String? payStackPublicKey = SharedPreferenceHelper.getString(Preferences.payStack_public_key);

  ///razorpay payment///
  late Razorpay _razorpay;

  ///PayStack Payment ///
  final Paystack _paystack = Paystack();
  String? paymentToken;
  bool _isPaystackReady = false;
  bool _subscriptionSubmitting = false;
  bool _pendingNeedsReview = false;
  static const _pendingStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  /// FlutterWave ///
  final String txRef = "";
  final String amount = "";

  String totalAmount = '';

  /// Radio Button ///
  int? selectedRadio;

  @override
  void initState() {
    super.initState();

    id = widget.id;
    plan = widget.plan;
    value = widget.value;

    var amountData = json.decode(plan!);

    totalAmount = amountData[value]['price'];

    settingRequest();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    _initializePaystack();
    _restorePendingCheckoutIndicator();
  }

  ///RazorPay Payment///
  void openCheckout() async {
    String? mobileNo = SharedPreferenceHelper.getString(Preferences.phone_no);
    String? email = SharedPreferenceHelper.getString(Preferences.email);

    var parseData = json.decode(plan!);

    var options = {
      'key': SharedPreferenceHelper.getString(Preferences.razor_key),
      'amount': num.parse("${parseData[value]['price']}") * 100,
      'name': 'Doctro',
      'description': '',
      'currency': SharedPreferenceHelper.getString(Preferences.currency_code),
      'prefill': {'contact': mobileNo, 'email': email},
      'external': {
        'wallets': ['paytm']
      }
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: e');
    }
  }

  @override
  void dispose() {
    super.dispose();
    _razorpay.clear();
  }

  @override
  Widget build(BuildContext context) {
    cod = SharedPreferenceHelper.getInt(Preferences.COD);
    payPal = SharedPreferenceHelper.getInt(Preferences.PayPal);
    razor = SharedPreferenceHelper.getInt(Preferences.RazorPay);
    stripe = SharedPreferenceHelper.getInt(Preferences.Stripe);
    payStack = SharedPreferenceHelper.getInt(Preferences.PayStack);
    flutterWave = SharedPreferenceHelper.getInt(Preferences.FlutterWave);

    return PopScope(
      canPop: !_paystackSubmitting && !_subscriptionSubmitting,
      child: Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          getTranslated(context, AppString.payment_method_heading).toString(),
          style: TextStyle(color: hintColor),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.keyboard_backspace_outlined,
            color: hintColor,
            size: 35.0,
          ),
          onPressed: (_paystackSubmitting || _subscriptionSubmitting) ? null : () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        child: ListView(
          children: [
            Column(
              children: [
                payPal == 1 && SharedPreferenceHelper.getString(Preferences.device_platform) == "Android"
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: Container(
                            decoration: BoxDecoration(boxShadow: [
                              BoxShadow(
                                color: grey.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 7,
                                offset: Offset(0, 3), // changes position of shadow
                              ),
                            ], borderRadius: BorderRadius.circular(20), color: colorWhite),
                            height: MediaQuery.of(context).size.height * 0.1,
                            width: MediaQuery.of(context).size.width,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 0, 0, 0),
                              child: Center(
                                child: RadioListTile<SingingCharacter>(
                                  controlAffinity: ListTileControlAffinity.trailing,
                                  title: Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/paypal.png",
                                        height: 30,
                                        width: 30,
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.03,
                                      ),
                                      Text(getTranslated(context, AppString.payment_gateway_paypal).toString(), style: TextStyle(fontSize: 16, color: colorBlack)),
                                    ],
                                  ),
                                  value: SingingCharacter.PayPal,
                                  activeColor: colorBlack,
                                  groupValue: _character,
                                  onChanged: (SingingCharacter? value) {
                                    if (_paystackSubmitting || _subscriptionSubmitting || _pendingNeedsReview) return;
                                    setState(() {
                                      _character = value;
                                    });
                                  },
                                ),
                              ),
                            )),
                      )
                    : Container(),
                razor == 1
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: Container(
                            decoration: BoxDecoration(boxShadow: [
                              BoxShadow(
                                color: grey.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 7,
                                offset: Offset(0, 3), // changes position of shadow
                              ),
                            ], borderRadius: BorderRadius.circular(20), color: colorWhite),
                            height: MediaQuery.of(context).size.height * 0.1,
                            width: MediaQuery.of(context).size.width,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(05, 0, 0, 0),
                              child: Center(
                                child: RadioListTile<SingingCharacter>(
                                  controlAffinity: ListTileControlAffinity.trailing,
                                  title: Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/razorpay.png",
                                        height: 40,
                                        width: 40,
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.02,
                                      ),
                                      Text(getTranslated(context, AppString.payment_gateway_razorpay).toString(), style: TextStyle(fontSize: 16, color: colorBlack)),
                                    ],
                                  ),
                                  value: SingingCharacter.RazorPay,
                                  activeColor: colorBlack,
                                  groupValue: _character,
                                  onChanged: (SingingCharacter? value) {
                                    if (_paystackSubmitting || _subscriptionSubmitting || _pendingNeedsReview) return;
                                    setState(() {
                                      _character = value;
                                    });
                                  },
                                ),
                              ),
                            )),
                      )
                    : Container(),
                stripe == 1
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: Container(
                            decoration: BoxDecoration(boxShadow: [
                              BoxShadow(
                                color: grey.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 7,
                                offset: Offset(0, 3), // changes position of shadow
                              ),
                            ], borderRadius: BorderRadius.circular(20), color: colorWhite),
                            height: MediaQuery.of(context).size.height * 0.1,
                            width: MediaQuery.of(context).size.width,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(05, 0, 0, 0),
                              child: Center(
                                child: RadioListTile<SingingCharacter>(
                                  controlAffinity: ListTileControlAffinity.trailing,
                                  title: Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/stripe.png",
                                        height: 40,
                                        width: 40,
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.02,
                                      ),
                                      Text(getTranslated(context, AppString.payment_gateway_stripe).toString(), style: TextStyle(fontSize: 16, color: colorBlack)),
                                    ],
                                  ),
                                  value: SingingCharacter.Stripe,
                                  activeColor: colorBlack,
                                  groupValue: _character,
                                  onChanged: (SingingCharacter? value) {
                                    if (_paystackSubmitting || _subscriptionSubmitting || _pendingNeedsReview) return;
                                    setState(() {
                                      _character = value;
                                    });
                                  },
                                ),
                              ),
                            )),
                      )
                    : Container(),
                flutterWave == 1
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: Container(
                            decoration: BoxDecoration(boxShadow: [
                              BoxShadow(color: grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 7, offset: Offset(0, 3)),
                            ], borderRadius: BorderRadius.circular(20), color: colorWhite),
                            height: MediaQuery.of(context).size.height * 0.1,
                            width: MediaQuery.of(context).size.width,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(05, 0, 0, 0),
                              child: Center(
                                child: RadioListTile<SingingCharacter>(
                                  controlAffinity: ListTileControlAffinity.trailing,
                                  title: Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/flutterwave.png",
                                        height: 40,
                                        width: 40,
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.02,
                                      ),
                                      Text(getTranslated(context, AppString.payment_gateway_flutter_wave).toString(), style: TextStyle(fontSize: 16, color: colorBlack)),
                                    ],
                                  ),
                                  value: SingingCharacter.FlutterWave,
                                  activeColor: colorBlack,
                                  groupValue: _character,
                                  onChanged: (SingingCharacter? value) {
                                    if (_paystackSubmitting || _subscriptionSubmitting || _pendingNeedsReview) return;
                                    setState(() {
                                      _character = value;
                                    });
                                  },
                                ),
                              ),
                            )),
                      )
                    : Container(),
                payStack == 1
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: Container(
                            decoration: BoxDecoration(boxShadow: [
                              BoxShadow(
                                color: grey.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 7,
                                offset: Offset(0, 3),
                              ),
                            ], borderRadius: BorderRadius.circular(20), color: colorWhite),
                            height: MediaQuery.of(context).size.height * 0.1,
                            width: MediaQuery.of(context).size.width,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(05, 0, 0, 0),
                              child: Center(
                                child: RadioListTile<SingingCharacter>(
                                  controlAffinity: ListTileControlAffinity.trailing,
                                  title: Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/paystack.png",
                                        height: 40,
                                        width: 40,
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.02,
                                      ),
                                      Text(getTranslated(context, AppString.payment_gateway_pay_stack).toString(), style: TextStyle(fontSize: 16, color: colorBlack)),
                                    ],
                                  ),
                                  value: SingingCharacter.PayStack,
                                  activeColor: colorBlack,
                                  groupValue: _character,
                                  onChanged: (SingingCharacter? value) {
                                    if (_paystackSubmitting || _subscriptionSubmitting || _pendingNeedsReview) return;
                                    setState(() {
                                      _character = value;
                                    });
                                  },
                                ),
                              ),
                            )),
                      )
                    : Container(),
                cod == 1
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: Container(
                            decoration: BoxDecoration(boxShadow: [
                              BoxShadow(
                                color: grey.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 7,
                                offset: Offset(0, 3),
                              ),
                            ], borderRadius: BorderRadius.circular(20), color: colorWhite),
                            height: MediaQuery.of(context).size.height * 0.1,
                            width: MediaQuery.of(context).size.width,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(05, 0, 0, 0),
                              child: Center(
                                child: RadioListTile<SingingCharacter>(
                                  controlAffinity: ListTileControlAffinity.trailing,
                                  title: Row(
                                    children: [
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.02,
                                      ),
                                      Text(getTranslated(context, AppString.payment_gateway_cod).toString(), style: TextStyle(fontSize: 16, color: colorBlack)),
                                    ],
                                  ),
                                  value: SingingCharacter.COD,
                                  activeColor: colorBlack,
                                  groupValue: _character,
                                  onChanged: (SingingCharacter? value) {
                                    if (_paystackSubmitting || _subscriptionSubmitting || _pendingNeedsReview) return;
                                    setState(() {
                                      _character = value;
                                    });
                                  },
                                ),
                              ),
                            )),
                      )
                    : Container(),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          child: GestureDetector(
            onTap: () {
              if (_paystackSubmitting || _subscriptionSubmitting) return;
              if (_pendingNeedsReview) {
                payStackFunction();
                return;
              }
              if (_character == null) return;
              str = "$_character";
              parts = str.split(".");
              startPart = parts[0].trim();
              paymentType = parts.sublist(1).join('.').trim();

              if (_character!.index == 0) {
                var passData = json.decode(plan!);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (BuildContext context) => PaypalPayment(
                      total: totalAmount,
                      duration: passData[value]['month'],
                      name: widget.name!,
                      onFinish: (number) async {
                        if (number != null && number.toString() != '') {
                          aPaymentToken = number.toString();
                          purchaseSubscriptions();
                        }
                      },
                    ),
                  ),
                );
              } else if (_character!.index == 1) {
                openCheckout();
              } else if (_character!.index == 2) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Stripe(
                      id: id,
                      plan: plan,
                      value: value,
                    ),
                  ),
                );
              } else if (_character!.index == 3) {
                _handlePaymentInitialization();
              } else if (_character!.index == 4) {
                payStackFunction();
              } else if (_character!.index == 5) {
                purchaseSubscriptions();
              }
            },
            child: Container(
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(color: grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 7, offset: Offset(0, 3)),
              ], borderRadius: BorderRadius.circular(20), color: loginButton),
              height: MediaQuery.of(context).size.height * 0.07,
              width: MediaQuery.of(context).size.width,
              child: Center(
                child: Text(
                  _paystackSubmitting || _subscriptionSubmitting
                      ? 'Checking payment…'
                      : _pendingNeedsReview
                          ? 'Check payment status'
                          : getTranslated(context, AppString.payment_gateway_pay).toString(),
                  style: TextStyle(color: colorWhite, fontSize: 20),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Future<BaseModel<Setting>> settingRequest() async {
    Setting response;
    try {
      response = await RestClient(RetroApi().dioData()).settingRequest();
      if (response.success == true) {
        if (response.data!.cod != null) {
          SharedPreferenceHelper.setInt(Preferences.COD, response.data!.cod!);
        } else {
          SharedPreferenceHelper.setInt(Preferences.COD, 0);
        }

        if (response.data!.paypal != null) {
          SharedPreferenceHelper.setInt(Preferences.PayPal, response.data!.paypal!);
        } else {
          SharedPreferenceHelper.setInt(Preferences.PayPal, 0);
        }

        if (response.data!.paystack != null) {
          SharedPreferenceHelper.setInt(Preferences.PayStack, response.data!.paystack!);
        } else {
          SharedPreferenceHelper.setInt(Preferences.PayStack, 0);
        }

        if (response.data!.razor != null) {
          SharedPreferenceHelper.setInt(Preferences.RazorPay, response.data!.razor!);
        } else {
          SharedPreferenceHelper.setInt(Preferences.RazorPay, 0);
        }

        if (response.data!.flutterwave != null) {
          SharedPreferenceHelper.setInt(Preferences.FlutterWave, response.data!.flutterwave!);
        } else {
          SharedPreferenceHelper.setInt(Preferences.FlutterWave, 0);
        }

        if (response.data!.stripe != null) {
          SharedPreferenceHelper.setInt(Preferences.Stripe, response.data!.stripe!);
        } else {
          SharedPreferenceHelper.setInt(Preferences.Stripe, 0);
        }

        setState(() {
          businessName = response.data!.businessName;
          email = response.data!.email;
          phone = response.data!.phone;
          paypalSandboxKey = response.data!.paypalSandboxKey;
          paypalProductionKey = response.data!.paypalProducationKey;
          payStackPublicKey = response.data!.paystackPublicKey;
          _initializePaystack();
          razorKey = response.data!.razorKey;
          stripePublicKey = response.data!.stripePublicKey;
          flutterWaveKey = response.data!.flutterwaveKey;
        });
      }
    } catch (error) {
      return BaseModel()..setException(ServerError.withError(error: error));
    }
    return BaseModel()..data = response;
  }

  Future<void> _initializePaystack() async {
    if (payStackPublicKey == null || payStackPublicKey!.isEmpty || payStackPublicKey == 'N_A') {
      _isPaystackReady = false;
      return;
    }
    try {
      _isPaystackReady = await _paystack.initialize(payStackPublicKey!, false);
    } catch (error) {
      Fluttertoast.showToast(
        gravity: ToastGravity.BOTTOM,
        msg: getTranslated(context, AppString.payment_not_complete).toString(),
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<BaseModel<PurchaseSubscription>> purchaseSubscriptions() async {
    if (_subscriptionSubmitting || _paystackSubmitting || !mounted ||
        _character == null) return BaseModel<PurchaseSubscription>();
    final parseData = json.decode(plan!);
    final isCod = _character == SingingCharacter.COD;
    final selectedId = id;
    final selectedDuration = int.tryParse("${parseData[value]['month']}");
    final selectedType = paymentType.toString();
    final reference = aPaymentToken ?? '';
    if (selectedId == null || selectedDuration == null ||
        (!isCod && reference.isEmpty)) return BaseModel<PurchaseSubscription>();
    setState(() => _subscriptionSubmitting = true);
    final Map<String, dynamic> body = {
      "subscription_id": selectedId,
      "payment_token": isCod ? '' : reference,
      "payment_status": isCod ? 0 : 1,
      "payment_type": selectedType,
      "duration": selectedDuration,
      "amount": "${parseData[value]['price']}",
    };

    try {
      final client = RestClient(RetroApi().dioData());
      final response = await client.purchaseSubscriptionRequest(body);
      if (!mounted) return BaseModel<PurchaseSubscription>()..data = response;
      final readback = await client.subscriptionRequest();
      if (response.success == true && !isCod &&
          isVerifiedPaidSubscription(readback,
              subscriptionId: selectedId,
              duration: selectedDuration,
              paymentType: selectedType,
              reference: reference)) {
        await _activateVerifiedSubscription();
      } else {
        _showUnconfirmedPayment();
      }
      return BaseModel<PurchaseSubscription>()..data = response;
    } catch (error) {
      _showUnconfirmedPayment();
      return BaseModel<PurchaseSubscription>()..setException(ServerError.withError(error: error));
    } finally {
      if (mounted) setState(() => _subscriptionSubmitting = false);
    }
  }

  ///FlutterWave Payment ///
  _handlePaymentInitialization() async {
    var parseData = json.decode(plan!);
    var amountToFlutterwave = num.parse("${parseData[value]['price']}");
    final Customer customer = Customer(name: SharedPreferenceHelper.getString(Preferences.name), phoneNumber: SharedPreferenceHelper.getString(Preferences.phone_no), email: SharedPreferenceHelper.getString(Preferences.email));
    final flutterwave = Flutterwave(
        publicKey: SharedPreferenceHelper.getString(Preferences.flutterWave_key),
        currency: SharedPreferenceHelper.getString(Preferences.currency_code),
        txRef: Uuid().v1(),
        amount: amountToFlutterwave.toString(),
        customer: customer,
        paymentOptions: "card",
        customization: Customization(title: "Doctro Patient"),
        redirectUrl: "https://www.google.com",
        isTestMode: true);
    final ChargeResponse response = await flutterwave.charge(context);
    if (response.transactionId!.isNotEmpty) {
      setState(() {
        aPaymentToken = response.transactionId;
        aPaymentToken != "" ? purchaseSubscriptions() : Fluttertoast.showToast(gravity: ToastGravity.BOTTOM, msg: getTranslated(context, AppString.payment_not_complete).toString(), toastLength: Toast.LENGTH_SHORT);
      });
    }
  }

  /// payStack payment ///

  bool _paystackSubmitting = false;

  String _pendingCheckoutKey() {
    final account = SharedPreferenceHelper.getString(Preferences.doctorId);
    if (int.tryParse(account) == null || int.parse(account) <= 0) {
      throw const FormatException('No verified checkout account.');
    }
    return 'care360.paystack.subscription.pending.$account';
  }

  bool _sameCheckoutAccount(String key) =>
      mounted && _pendingCheckoutKey() == key;

  Future<void> _restorePendingCheckoutIndicator() async {
    try {
      final key = _pendingCheckoutKey();
      final raw = await _pendingStorage.read(key: key);
      if (_sameCheckoutAccount(key) && !_paystackSubmitting) {
        setState(() => _pendingNeedsReview = raw != null);
      }
    } catch (_) {
      // Do not initiate another payment if the pending state cannot be read.
      if (mounted) setState(() => _pendingNeedsReview = true);
    }
  }

  void _showUnconfirmedPayment() {
    if (!mounted) return;
    Fluttertoast.showToast(
      msg: 'Payment is not confirmed. If you paid, do not pay again; check the payment status or contact support.',
      toastLength: Toast.LENGTH_LONG,
    );
  }

  Future<void> _activateVerifiedSubscription() async {
    if (!mounted) return;
    await SharedPreferenceHelper.setInt(Preferences.subscription_status, 1);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, "loginHome");
    Fluttertoast.showToast(
      gravity: ToastGravity.BOTTOM,
      msg: getTranslated(context, AppString.payment_success).toString(),
      toastLength: Toast.LENGTH_SHORT,
    );
  }

  Future<bool> _readConfirmedPaystack(
    String key,
    PendingPaystackSubscription pending,
  ) async {
    if (!_sameCheckoutAccount(key)) return false;
    try {
      final snapshot = await RestClient(RetroApi().dioData()).subscriptionRequest();
      return _sameCheckoutAccount(key) && pending.isConfirmed(snapshot);
    } catch (_) {
      return false;
    }
  }

  Future<void> _settlePaystack(
    String key,
    PendingPaystackSubscription pending,
  ) async {
    if (!_sameCheckoutAccount(key)) return;
    var confirmed = await _readConfirmedPaystack(key, pending);
    if (!confirmed && !pending.submissionAttempted && _sameCheckoutAccount(key)) {
      final attempted = pending.markSubmissionAttempted();
      // Persist the at-most-one submission decision BEFORE the request. A
      // timeout/restart is not authorization to replay a potentially committed
      // purchase or initiate a second charge.
      await _pendingStorage.write(key: key, value: attempted.encode());
      if (!_sameCheckoutAccount(key)) return;
      try {
        await RestClient(RetroApi().dioData()).purchaseSubscriptionRequest({
          'subscription_id': attempted.subscriptionId,
          'duration': attempted.duration,
          'payment_type': 'PAYSTACK',
          'payment_status': 1,
          'payment_token': attempted.reference,
        });
      } catch (_) {
        // The transaction may have committed before the response was lost.
      }
      confirmed = await _readConfirmedPaystack(key, attempted);
    }
    if (!_sameCheckoutAccount(key)) return;
    if (confirmed) {
      await _pendingStorage.delete(key: key);
      if (!_sameCheckoutAccount(key)) return;
      setState(() => _pendingNeedsReview = false);
      await _activateVerifiedSubscription();
    } else {
      setState(() => _pendingNeedsReview = true);
      _showUnconfirmedPayment();
    }
  }

  Future<void> payStackFunction() async {
    if (_paystackSubmitting || _subscriptionSubmitting || !mounted) return;
    setState(() => _paystackSubmitting = true);
    try {
      final key = _pendingCheckoutKey();
      final raw = await _pendingStorage.read(key: key);
      if (!_sameCheckoutAccount(key)) return;
      if (raw != null) {
        // A restarted screen must recheck the existing transaction, never
        // launch a second payment to recover the previous one.
        setState(() => _pendingNeedsReview = true);
        await _settlePaystack(key, PendingPaystackSubscription.decode(raw));
        return;
      }
      if (!_isPaystackReady) await _initializePaystack();
      if (!_sameCheckoutAccount(key)) return;
      if (!_isPaystackReady) {
        _showUnconfirmedPayment();
        return;
      }
      final parseData = json.decode(plan!);
      final selectedId = id;
      final selectedDuration = int.tryParse("${parseData[value]['month']}");
      final amount = num.tryParse("${parseData[value]['price']}");
      if (selectedId == null || selectedDuration == null ||
          selectedDuration <= 0 || amount == null || !amount.isFinite || amount <= 0) {
        _showUnconfirmedPayment();
        return;
      }
      final session = await _createPaystackSession(amount);
      if (!_sameCheckoutAccount(key)) return;
      if (session == null) {
        _showUnconfirmedPayment();
        return;
      }
      final pending = PendingPaystackSubscription(
        reference: session.reference,
        subscriptionId: selectedId,
        duration: selectedDuration,
      );
      // Make recovery durable and account-scoped before native checkout opens.
      await _pendingStorage.write(key: key, value: pending.encode());
      if (!_sameCheckoutAccount(key)) return;
      setState(() => _pendingNeedsReview = true);
      final response = await _paystack.launch(session.accessCode);
      if (!_sameCheckoutAccount(key)) return;
      if (isTerminalUnsuccessfulPaystackResult(response.status)) {
        await _pendingStorage.delete(key: key);
        if (_sameCheckoutAccount(key)) {
          setState(() => _pendingNeedsReview = false);
          Fluttertoast.showToast(
            msg: getTranslated(context, AppString.payment_not_complete).toString(),
            toastLength: Toast.LENGTH_SHORT,
          );
        }
        return;
      }
      if (response.status == "success" && response.reference == pending.reference) {
        await _settlePaystack(key, pending);
      } else {
        _showUnconfirmedPayment();
      }
    } catch (_) {
      // An exception is not definitive evidence that payment failed.
      if (mounted) {
        setState(() => _pendingNeedsReview = true);
        _showUnconfirmedPayment();
      }
    } finally {
      if (mounted) setState(() => _paystackSubmitting = false);
    }
  }

  Future<Care360PaystackSession?> _createPaystackSession(num amount) async {
    try {
      final currency = SharedPreferenceHelper.getString(Preferences.currency_code);
      if (currency == null) return null;
      final session = await Care360PaystackClient(RetroApi().dioData(),
        apiBase: Uri.parse(Apis.baseUrl)).initialize(amount: amount, currency: currency.toUpperCase());
      return session;
    } catch (_) {
      Fluttertoast.showToast(msg: getTranslated(context, AppString.payment_not_complete).toString());
      return null;
    }
  }

  // RazorPay Success Method //

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    aPaymentToken = response.paymentId;
    aPaymentToken != "" ? purchaseSubscriptions() : Fluttertoast.showToast(msg: getTranslated(context, AppString.payment_not_complete).toString(), toastLength: Toast.LENGTH_SHORT);
  }

  void _handlePaymentError(PaymentFailureResponse response) {}

  void _handleExternalWallet(ExternalWalletResponse response) {
    Fluttertoast.showToast(gravity: ToastGravity.BOTTOM, msg: "EXTERNAL_WALLET: " + response.walletName!, toastLength: Toast.LENGTH_SHORT);
  }
}
