/// Application-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Khadvanthali Family';
  static const String appVersion = '1.0.0';

  // Supabase Configuration
  // TODO: Replace with your actual Supabase URL and Anon Key
  static const String supabaseUrl = 'https://ptxjyigufqfodhujgsue.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB0eGp5aWd1ZnFmb2RodWpnc3VlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjczNDM1ODgsImV4cCI6MjA4MjkxOTU4OH0.M541DjeyAKQyYquKU2O4q2i7tSMHM_oRCk-5QqzspO8';

  // Google OAuth Configuration
  // Web Client ID from Google Cloud Console
  static const String googleClientId =
      '503324263072-tkniqh5nd7h554fb8a05oeo8meefnm4u.apps.googleusercontent.com';


  // OneSignal Configuration
  static const String oneSignalAppId = '4b5671f4-8910-49e4-ada8-4d05d4e4b9dc';

  // Web App Configuration
  static const String productionWebUrl = 'https://khadvanthali.web.app';

  // Supabase OAuth Callback URL
  // This URL must be registered in Google Cloud Console under "Authorized redirect URIs"
  static const String supabaseCallbackUrl =
      'https://ptxjyigufqfodhujgsue.supabase.co/auth/v1/callback';

  // Storage Bucket Names
  static const String profileImagesBucket = 'profile-images';
  static const String chatImagesBucket = 'chat-images';
  static const String advertisementsBucket = 'advertisements';
  static const String formUploadsBucket = 'form-uploads';
  static const String celebrationsBucket = 'celebrations';
  static const String appBuildsBucket = 'app-builds';

  // File Upload Limits
  static const int maxImageSizeBytes = 10 * 1024 * 1024; // 10MB
  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10MB

  // Allowed File Extensions
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];
  static const List<String> allowedVideoExtensions = [
    'mp4',
    'mov',
    'avi',
    'mkv',
    'webm',
  ];
  static const List<String> allowedDocumentExtensions = ['pdf'];

  // Pagination
  static const int defaultPageSize = 20;
  static const int messagesPageSize = 50;

  // Default Group
  static const String defaultGroupName = 'General';

  // Error Messages
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError =
      'Network error. Please check your connection.';
  static const String authError = 'Authentication failed. Please log in again.';
  static const String permissionError =
      'You do not have permission to perform this action.';

  // Success Messages
  static const String loginSuccess = 'Login successful!';
  static const String logoutSuccess = 'Logged out successfully.';
  static const String profileUpdated = 'Profile updated successfully.';
  static const String familyMemberAdded = 'Family member added successfully.';
  static const String groupCreated = 'Group created successfully.';
  static const String messageDelivered = 'Message delivered.';
  static const String advertisementPosted =
      'Advertisement posted successfully.';
  static const String formSubmitted = 'Form submitted successfully.';

  // Indian Relationships (for family members)
  static const List<String> indianRelationships = [
    'Father',
    'Mother',
    'Son',
    'Daughter',
    'Brother',
    'Sister',
    'Grandfather',
    'Grandmother',
    'Grandson',
    'Granddaughter',
    'Uncle (Chacha)',
    'Uncle (Mama)',
    'Uncle (Tau)',
    'Uncle (Fufa)',
    'Aunt (Chachi)',
    'Aunt (Mami)',
    'Aunt (Tai)',
    'Aunt (Bua)',
    'Aunt (Mausi)',
    'Nephew (Bhanja)',
    'Nephew (Bhatija)',
    'Niece (Bhanji)',
    'Niece (Bhatiji)',
    'Husband',
    'Wife',
    'Father-in-law',
    'Mother-in-law',
    'Son-in-law',
    'Daughter-in-law',
    'Brother-in-law (Jija)',
    'Brother-in-law (Sala)',
    'Brother-in-law (Devar)',
    'Brother-in-law (Jeth)',
    'Sister-in-law (Saali)',
    'Sister-in-law (Nanad)',
    'Sister-in-law (Bhabhi)',
    'Cousin',
  ];

  // Bilingual Relationship Translations
  static const Map<String, String> relationshipTranslations = {
    'Father': 'પિતા',
    'Mother': 'માતા',
    'Son': 'દીકરો',
    'Daughter': 'દીકરી',
    'Brother': 'ભાઈ',
    'Sister': 'બહેન',
    'Grandfather': 'દાદા',
    'Grandmother': 'દાદી',
    'Grandson': 'પૌત્ર',
    'Granddaughter': 'પૌત્રી',
    'Uncle (Chacha)': 'કાકા',
    'Uncle (Mama)': 'મામા',
    'Uncle (Tau)': 'મોટા પપ્પા',
    'Uncle (Fufa)': 'ફુવા',
    'Aunt (Chachi)': 'કાકી',
    'Aunt (Mami)': 'મામી',
    'Aunt (Tai)': 'મોટા મમ્મી',
    'Aunt (Bua)': 'ફોઈ',
    'Aunt (Mausi)': 'માસી',
    'Nephew (Bhanja)': 'ભાણો',
    'Nephew (Bhatija)': 'ભત્રીજો',
    'Niece (Bhanji)': 'ભાણી',
    'Niece (Bhatiji)': 'ભત્રીજી',
    'Husband': 'પતિ',
    'Wife': 'પત્ની',
    'Father-in-law': 'સસરા',
    'Mother-in-law': 'સાસુ',
    'Son-in-law': 'જમાઈ',
    'Daughter-in-law': 'પુત્રવધૂ',
    'Brother-in-law (Jija)': 'બનેવી',
    'Brother-in-law (Sala)': 'સાળો',
    'Brother-in-law (Devar)': 'દિયર',
    'Brother-in-law (Jeth)': 'જેઠ',
    'Sister-in-law (Saali)': 'સાળી',
    'Sister-in-law (Nanad)': 'નણંદ',
    'Sister-in-law (Bhabhi)': 'ભાભી',
    'Cousin': 'પિતરાઈ',
  };


  // Education Levels
  static const List<String> educationLevels = [
    'No Study',
    'School',
    'College',
    'Degree',
  ];

  // Marital Status Options
  static const List<String> maritalStatusOptions = [
    'Single',
    'Married',
    'Divorced',
    'Widowed',
  ];

  // Blood Groups
  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  // Role Display Names
  static const Map<String, String> roleDisplayNames = {
    'developer': 'Developer',
    'head_admin': 'Head Admin',
    'admin': 'Admin',
    'user': 'User',
  };

  // Status Display Names
  static const Map<String, String> statusDisplayNames = {
    'pending': 'Pending Approval',
    'approved': 'Approved',
    'rejected': 'Rejected',
  };
}
