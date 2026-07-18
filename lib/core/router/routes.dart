abstract final class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const otp = '/otp';
  static const createProfile = '/create-profile';

  static const home = '/home';
  static const homeMap = '/live-map';
  static const homeChat = '/chats';
  static const homeSettings = '/account';

  static const mapStandalone = '/map';
  static const members = '/members';
  static const memberDetail = '/members/:memberId';
  static const invite = '/invite';
  static const places = '/places';
  static const geofences = '/geofences';
  static const sos = '/sos';
  static const trips = '/trips';
  static const tripDetail = '/trips/:tripId';
  static const tripInsights = '/trips/insights';
  static const tripReports = '/trips/reports';
  static const notifications = '/notifications';
  static const chatConversation = '/chat/:chatId';
  static const profile = '/profile';
  static const privacy = '/privacy';
  static const subscription = '/subscription';
  static const locationHistory = '/members/:memberId/history';

  static const circles = '/circles';
  static const createCircle = '/circles/create';
  static const friends = '/friends';
  static const joinCircle = '/circles/join';
}
