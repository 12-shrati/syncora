import 'package:flutter/material.dart';

/// Constants for the sync feature
class SyncConstants {
  // Sync Status Values
  static const String statusSuccess = 'success';
  static const String statusFailed = 'failed';
  static const String statusSyncing = 'syncing';
  static const String statusPending = 'pending';

  // Sync Operation Values
  static const String operationCreate = 'create';
  static const String operationUpdate = 'update';
  static const String operationDelete = 'delete';

  // Status Colors
  static const Color successColor = Colors.green;
  static const Color failedColor = Colors.red;
  static const Color syncingColor = Colors.blue;
  static const Color pendingColor = Colors.orange;

  // Status Icons
  static const IconData successIcon = Icons.check_circle;
  static const IconData failedIcon = Icons.error_outline;
  static const IconData syncingIcon = Icons.sync;
  static const IconData pendingIcon = Icons.schedule;

  // UI Constants
  static const double emptyStateIconSize = 64;
  static const double retryBadgeBorderRadius = 2.0;
  static const double logTileMinHeight = 72;
  static const double logTileMaxHeight = 120;

  // Colors
  static const Color emptyStateIconColor = Colors.grey;
  static const Color retryBadgeBackgroundColor = Color(
    0xFFFFF3E0,
  ); // Colors.orange[100]
  static const Color retryBadgeTextColor = Color(
    0xFFE65100,
  ); // Colors.orange[900]
  static const Color errorTextColor = Colors.red;
}
