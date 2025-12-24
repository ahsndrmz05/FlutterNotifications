import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Timezone Database
  tz.initializeTimeZones();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const NotificationScreen(),
    );
  }
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Dropdown Initial Values
  String selectedUnit = 'Seconds';
  int selectedValue = 5;

  final List<String> timeUnits = ['Seconds', 'Minutes', 'Hours'];
  final List<int> timeValues = [5, 10, 15, 20];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    // 1. Android Settings
    // Ensure '@mipmap/ic_launcher' exists in android/app/src/main/res/mipmap-*/
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 2. iOS Settings (Basic)
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    // 3. Initialize Plugin
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // 4. Request Permissions (REQUIRED for Android 13+)
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  Future<void> _scheduleNotification() async {
    int durationInSeconds = 0;

    switch (selectedUnit) {
      case 'Seconds':
        durationInSeconds = selectedValue;
        break;
      case 'Minutes':
        durationInSeconds = selectedValue * 60;
        break;
      case 'Hours':
        durationInSeconds = selectedValue * 3600;
        break;
    }

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        0, // ID
        'Water Notification', // Title
        'Task 1', // Body
        tz.TZDateTime.now(tz.local).add(Duration(seconds: durationInSeconds)),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'channel_id_1',
            'Water Reminders',
            channelDescription: 'Reminders to drink water',
            importance: Importance.max,
            priority: Priority.high,
            // Shows notification even when screen is locked
            visibility: NotificationVisibility.public, 
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Notification scheduled in $selectedValue $selectedUnit')),
      );
    } catch (e) {
      print("Error scheduling notification: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _cancelNotification() async {
    await flutterLocalNotificationsPlugin.cancel(0);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification cancelled')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Notification'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Task 1',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Dropdowns
            Row(
              children: [
                DropdownButton<String>(
                  value: selectedUnit,
                  items: timeUnits.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      selectedUnit = newValue!;
                    });
                  },
                ),
                const SizedBox(width: 40),
                DropdownButton<int>(
                  value: selectedValue,
                  items: timeValues.map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text(value.toString()),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      selectedValue = newValue!;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                ),
                onPressed: _scheduleNotification,
                child: const Text('schedule notification'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                ),
                onPressed: _cancelNotification,
                child: const Text('cancel schedule notification'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}