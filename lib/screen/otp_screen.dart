import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:dio/dio.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  final String otpCode;

  OtpScreen({required this.phone, required this.otpCode});

  @override
  _OtpScreenState createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final otpController = TextEditingController();
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool isLoading = false;
  int secondsRemaining = 60;
  Timer? countdownTimer;
  bool canResend = false;

  @override
  void initState() {
    super.initState();
    showOtpNotification(widget.otpCode);
    startCountdown();
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  void startCountdown() {
    setState(() {
      secondsRemaining = 60;
      canResend = false;
    });

    countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (secondsRemaining == 0) {
        timer.cancel();
        setState(() {
          canResend = true;
        });
      } else {
        setState(() {
          secondsRemaining--;
        });
      }
    });
  }

  void showOtpNotification(String otp) async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'otp_channel',
          'OTP Notifications',
          channelDescription: 'Channel for OTP',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      'Your OTP Code',
      'OTP: $otp',
      platformChannelSpecifics,
    );
  }

  // Verify OTP
  void verifyOtp() async {
    setState(() => isLoading = true);
    try {
      var dio = Dio();
      var response = await dio.post(
        'http://192.168.100.39:8000/api/verify-otp',
        data: {'phone': widget.phone, 'otp': otpController.text},
      );

      setState(() => isLoading = false);

      if (response.data['status'] == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('OTP Verified!')));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(response.data['message'])));
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Server Error: $e')));
    }
  }

  // Resend OTP
  void resendOtp() async {
    setState(() => isLoading = true);
    try {
      var dio = Dio();
      var response = await dio.post(
        'http://192.168.100.39:8000/api/resend-otp',
        data: {'phone': widget.phone},
      );

      setState(() => isLoading = false);

      if (response.data['status'] == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('OTP Resent!')));
        otpController.clear();
        showOtpNotification(response.data['otp_code'].toString());
        startCountdown();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(response.data['message'])));
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Server Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Enter OTP")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text("OTP sent to ${widget.phone}", style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            TextField(
              controller: otpController,
              decoration: InputDecoration(labelText: "Enter OTP"),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            Text(
              canResend
                  ? "You can resend OTP now"
                  : "Resend OTP in $secondsRemaining sec",
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 20),
            isLoading
                ? CircularProgressIndicator()
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: verifyOtp,
                        child: Text("Verify OTP"),
                      ),
                      ElevatedButton(
                        onPressed: canResend ? resendOtp : null,
                        child: Text("Resend OTP"),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

// Dummy Home Screen
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home")),
      body: Center(child: Text("Welcome!")),
    );
  }
}
