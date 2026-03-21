/// App-wide string constants
class StringConstants {
  // App Title
  static const String appTitle = 'Syncora';
  static const String appLogo = 'S';

  // Splash Screen - Loading
  static const String initializing = 'Initializing...';

  // Splash Screen - Success
  static const String readyToSync = 'Ready to sync';
  static const String offlineMode = 'Offline mode';

  // Splash Screen - Error
  static const String initializationError = 'Initialization Error';
  static const String checkInternetMessage =
      'Please check your internet connection and try again.';
  static const String retryButton = 'Retry';

  // Dashboard Screen
  static const String dashboardTitle = 'Dashboard';
  static const String dashboardWelcome = 'Welcome to Syncora';
  static const String dashboardSubtitle = 'Your task synchronization dashboard';
  static const String getStartedButton = 'Get Started';
  static const String dashboardInitializedMessage =
      'Dashboard initialized successfully!';

  // Tasks
  static const String tasksTitle = 'Tasks';
  static const String noTasksMessage = 'No tasks yet';
  static const String loadingTasks = 'Loading tasks...';
  static const String createNewTask = 'Create New Task';
  static const String addTaskHint = 'Enter task title';
  static const String status = 'Status';
  static const String syncStatus = 'Sync Status';
  static const String offline = 'You are offline';
  static const String pendingStatus = 'Pending';
  static const String inProgressStatus = 'In Progress';
  static const String completedStatus = 'Completed';
  static const String syncedStatus = 'Synced';
  static const String syncingStatus = 'Syncing...';
  static const String failedStatus = 'Failed';
  static const String unsyncedStatus = 'Unsynced';
  static const String deleteTask = 'Delete';
  static const String markComplete = 'Mark Complete';
  static const String markInProgress = 'Mark In Progress';
  static const String taskDeletedMessage = 'Task deleted';

  // Task Form Screen
  static const String editTask = 'Edit Task';
  static const String createTaskForm = 'Create Task';
  static const String taskTitle = 'Title';
  static const String taskDescription = 'Description';
  static const String taskDescriptionHint = 'Enter task description (optional)';
  static const String taskPriority = 'Priority';
  static const String lowPriority = 'Low';
  static const String mediumPriority = 'Medium';
  static const String highPriority = 'High';
  static const String taskDueDate = 'Due Date';
  static const String noDueDateSet = 'No date set';
  static const String updateTask = 'Update Task';
  static const String saveTask = 'Save Task';
  static const String titleRequired = 'Title is required';
  static const String titleMinLength = 'Title must be at least 3 characters';
  static const String failedToSaveTask = 'Failed to save task';
  static const String tryAgain = 'Try Again';

  // Sync Status Screen
  static const String syncQueue = 'Sync Queue';
  static const String noQueueItems = 'No items in queue';
  static const String queueEmpty = 'Queue is empty - everything is synced!';
  static const String manualSync = 'Sync Now';
  static const String retryFailed = 'Retry Failed';
  static const String clearSuccessful = 'Clear Success';
  static const String clearQueue = 'Clear Queue';
  static const String viewSyncQueue = 'View Sync Queue';
  static const String syncQueueEmpty = 'Queue is empty';
  static const String syncing = 'Syncing...';
  static const String syncCompleted = 'Sync completed successfully';
  static const String syncFailed = 'Sync failed';
  static const String noFailedItems = 'No failed items';
  static const String retryItem = 'Retry';
  static const String removeItem = 'Remove';
  static const String syncType = 'Type';
  static const String syncTypeCreate = 'Create';
  static const String syncTypeUpdate = 'Update';
  static const String syncTypeDelete = 'Delete';
  static const String syncItemStatus = 'Status';
  static const String syncPending = 'Pending';
  static const String syncSyncing = 'Syncing';
  static const String syncSuccess = 'Success';
  static const String syncFailed2 = 'Failed';
  static const String errorMessage = 'Error';
  static const String retryCount = 'Retries';
  static const String createdAt = 'Created';
  static const String lastAttempt = 'Last Attempt';
  static const String pendingItems = 'Pending';
  static const String syncingItems = 'Syncing';
  static const String failedItems = 'Failed';
  static const String successItems = 'Success';
  static const String totalItems = 'Total';
  static const String noItemsToSync = 'No pending or failed items to sync';

  // Sync Logs Screen
  static const String syncLogs = 'Sync Logs';
  static const String noSyncLogs = 'No sync logs';
  static const String syncOperationsAppearHere =
      'Sync operations will appear here';
  static const String syncLogDetails = 'Sync Log Details';
  static const String taskId = 'Task ID';
  static const String retryAttempt = 'Retry Attempt';
  static const String statusCode = 'Status Code';
  static const String error = 'Error';
  static const String close = 'Close';
  static const String cancel = 'Cancel';
  static const String clear = 'Clear';
  static const String logDetails = 'Log Details';
  static const String operation = 'Operation';
  static const String duration = 'Duration';
  static const String timestamp = 'Timestamp';
  static const String clearLogs = 'Clear Logs';
  static const String clearLogsConfirm =
      'Are you sure you want to delete all sync logs?';

  // Date formatting
  static const String justNow = 'Just now';
  static const String minutesAgo = 'm ago';
  static const String hoursAgo = 'h ago';
  static const String daysAgo = 'd ago';
  static const String now = 'now';
  static const String taskIdPrefix = 'Task ID: ';
  static const String retriesPrefix = 'Retries: ';
  static const String createdPrefix = 'Created: ';
  static const String attemptedPrefix = 'Attempted: ';
  static const String of = ' of ';

  // Error Tracking Screen
  static const String errorTracking = 'Error Tracking';
  static const String errorStatistics = 'Error Statistics';
  static const String totalErrors = 'Total Errors';
  static const String unresolvedErrors = 'Unresolved';
  static const String resolvedErrors = 'Resolved';
  static const String errorTypes = 'Error Types';
  static const String resolutionRate = 'Resolution Rate';
  static const String errorDetails = 'Error Details';
  static const String errorType = 'Error Type';
  static const String failures = 'Failures';
  static const String resolution = 'Resolution';
  static const String networkError = 'Network';
  static const String timeoutError = 'Timeout';
  static const String validationError = 'Validation';
  static const String serverError = 'Server';
  static const String noErrors = 'No errors';
  static const String recentErrors = 'Recent Errors';

  // Analytics Dashboard Screen
  static const String analyticsDashboard = 'Analytics Dashboard';
  static const String summary = 'Summary';
  static const String totalEvents = 'Total Events';
  static const String averageDuration = 'Average Duration';
  static const String eventsByCategory = 'Events by Category';
  static const String recentEvents = 'Recent Events';
  static const String eventName = 'Event';
  static const String category = 'Category';
  static const String properties = 'Properties';
  static const String noEvents = 'No events';
  static const String eventDetails = 'Event Details';
}
