import 'package:http/http.dart' as http;
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmailNotificationService {
  final String _username = 'lakshya5120232@gmail.com';
  final String _password = 'rncn vucj tzhm tvgf';

  /// Check if email notifications are enabled in settings
  Future<bool> _isEmailEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('emailNotifications') ?? true;
  }

  /// Sends a notification using the provided Gmail credentials
  Future<void> _sendEmailDirectly({
    required String recipientEmail,
    required String subject,
    required String message,
  }) async {
    if (!await _isEmailEnabled()) return;

    final smtpServer = gmail(_username, _password);

    final emailMessage = Message()
      ..from = Address(_username, 'MatchMat')
      ..recipients.add(recipientEmail)
      ..subject = subject
      ..text = message;

    try {
      await send(emailMessage, smtpServer);
    } catch (e) {
      print('Error sending email: $e');
      rethrow;
    }
  }

  /// Sends a request to a backend API (as per instructions)
  /// Fallback to direct SMTP if URL is placeholder
  Future<void> _sendEmail({
    required String recipientEmail,
    required String subject,
    required String message,
  }) async {
    if (!await _isEmailEnabled()) return;

    const String apiUrl = "https://your-api/send-email";

    if (apiUrl.contains("your-api")) {
      // If API URL is still a placeholder, use direct SMTP
      await _sendEmailDirectly(
        recipientEmail: recipientEmail,
        subject: subject,
        message: message,
      );
      return;
    }

    final url = Uri.parse(apiUrl);
    final response = await http.post(
      url,
      body: {
        "email": recipientEmail,
        "subject": subject,
        "message": message,
      },
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to send email notification via API");
    }
  }

  Future<void> sendTeamCreatedNotification(String email, String teamName) async {
    await _sendEmail(
      recipientEmail: email,
      subject: "Team Created Successfully",
      message: "Hello,\n\nYour cricket team '$teamName' has been successfully created in MatchMat.\n\nYou can now add players and track their performance.\n\nThank you for using MatchMat.",
    );
  }

  Future<void> sendPlayerAddedNotification(String email, String playerName, String teamName) async {
    await _sendEmail(
      recipientEmail: email,
      subject: "Player Added to Team",
      message: "Hello,\n\nPlayer '$playerName' has been added to your team '$teamName'.\n\nKeep tracking their performance on MatchMat!",
    );
  }

  Future<void> sendPerformanceUpdatedNotification(String email, String playerName) async {
    await _sendEmail(
      recipientEmail: email,
      subject: "Player Performance Updated",
      message: "Hello,\n\nThe performance statistics for player '$playerName' have been updated.\n\nCheck the dashboard for details.",
    );
  }

  Future<void> sendMatchReminder(String email, String matchDetails) async {
    await _sendEmail(
      recipientEmail: email,
      subject: "Match Reminder",
      message: "Hello,\n\nDon't forget your upcoming match: $matchDetails.\n\nGood luck!",
    );
  }

  Future<void> sendAccountActivityNotification(String email, String activity) async {
    await _sendEmail(
      recipientEmail: email,
      subject: "MatchMat Account Activity Notification",
      message: "Hello,\n\nWe noticed new activity on your MatchMat account: $activity.\n\nIf this wasn't you, please contact support immediately.",
    );
  }
}

