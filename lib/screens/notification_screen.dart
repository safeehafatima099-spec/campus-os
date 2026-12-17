import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationService _notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(child: Image.asset('assets/campus_building.png', fit: BoxFit.cover)),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
              child: Container(color: Colors.black.withValues(alpha: 0.5)),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text('Notifications', style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                // Real-time List
                Expanded(
                  child: StreamBuilder<List<CampusNotification>>(
                    stream: _notificationService.getNotifications(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: Colors.white));
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Center(child: Text('No notifications yet.', style: GoogleFonts.poppins(color: Colors.white70)));
                      }

                      final notifications = snapshot.data!;

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {
                          final notif = notifications[index];
                          return _buildDismissibleCard(notif);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dismissible (Swipe to Delete) Widget
  Widget _buildDismissibleCard(CampusNotification notif) {
    return Dismissible(
      key: Key(notif.id),
      direction: DismissDirection.endToStart, // delet by swiping left
      onDismissed: (direction) {
        _notificationService.deleteNotification(notif.id); // Database se delete
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification deleted'), backgroundColor: Colors.redAccent),
        );
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 30),
      ),
      child: GestureDetector(
        onTap: () {
          _notificationService.markAsRead(notif.id); // Read mark karein
        },
        child: _buildNotificationCard(notif),
      ),
    );
  }

  // Notification Card UI
  Widget _buildNotificationCard(CampusNotification notif) {
    IconData icon = Icons.notifications;
    Color color = Colors.blue;

    if (notif.type == 'assignment') {
      icon = Icons.assignment; color = Colors.orange;
    } else if (notif.type == 'exam') {
      icon = Icons.warning; color = Colors.redAccent;
    } else if (notif.type == 'class') {
      icon = Icons.schedule; color = Colors.green;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: notif.isRead ? Colors.white.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.2), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notif.title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text(notif.message, style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                const SizedBox(height: 8),
                Text(DateFormat('MMM dd, yyyy - hh:mm a').format(notif.timestamp), style: GoogleFonts.poppins(fontSize: 11, color: Colors.white38)),
              ],
            ),
          ),
          if (!notif.isRead)
            Container(
              height: 10, width: 10,
              decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}