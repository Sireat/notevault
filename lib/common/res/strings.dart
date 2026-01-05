/// Centralized string constants for the app
class AppStrings {
  AppStrings._();

  // App name
  static const String appName = 'NoteVault';

  // Authentication
  static const String login = 'Login';
  static const String signUp = 'Sign Up';
  static const String logout = 'Logout';
  static const String logoutConfirmation = 'Logout Confirmation';
  static const String logoutMessage = 'Are you sure you want to logout?';
  static const String confirmLogout = 'Yes, Logout';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String signUpHere = 'Sign up here';
  static const String loginHere = 'Login here';

  // Notes
  static const String notes = 'Notes';
  static const String myNotes = 'My Notes';
  static const String createNote = 'Create Note';
  static const String editNote = 'Edit Note';
  static const String noteTitle = 'Title';
  static const String noteContent = 'Content';
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String noNotes = 'No notes yet';
  static const String noNotesMessage = 'Create your first note to get started!';
  static const String emptyTitle = 'Title cannot be empty';
  static const String emptyContent = 'Content cannot be empty';

  // Errors
  static const String error = 'Error';
  static const String somethingWentWrong = 'Something went wrong';
  static const String networkError = 'Network error';
  static const String offlineMessage = 'You are offline. Please check your connection.';
  static const String loginError = 'Login failed. Please check your credentials.';
  static const String signUpError = 'Sign up failed. Please try again.';
  static const String logoutError = 'Logout failed';
  static const String loadNotesError = 'Failed to load notes';
  static const String createNoteError = 'Failed to create note';
  static const String updateNoteError = 'Failed to update note';
  static const String deleteNoteError = 'Failed to delete note';

  // Validation
  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordTooShort = 'Password must be at least 6 characters';
  static const String passwordsDoNotMatch = 'Passwords do not match';

  // Success
  static const String noteCreated = 'Note created successfully';
  static const String noteUpdated = 'Note updated successfully';
  static const String noteDeleted = 'Note deleted successfully';
  static const String loginSuccess = 'Logged in successfully';
  static const String signUpSuccess = 'Account created successfully';
}

