class Constants {
  // Live Railway backend URL
  static const String baseUrl = 'https://zariya-backend-production.up.railway.app/api';
  
  static const List<String> mainCategories = [
    'education', 'health', 'medical', 'environment', 'poverty', 'animals'
  ];
  
  static const Map<String, String> categoryIcons = {
    'education': '📚',
    'health': '🚑',
    'medical': '🏥',
    'environment': '🌿',
    'poverty': '🤝',
    'animals': '🐾',
  };
}