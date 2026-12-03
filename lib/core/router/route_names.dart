class RouteNames {
  RouteNames._();

  static const welcome = '/welcome';
  static const designGallery = '/design-gallery';
  static const login = '/login';
  static const register = '/register';

  static const home = '/home';
  static const campaigns = '/campaigns';
  static const calendar = '/calendar';
  static const insights = '/insights';
  static const profile = '/profile';

  static const instagramConnect = '/instagram/connect';
  static const miniGame = '/mini-game';
  static const feedback = '/feedback';

  // Halaman campaign (layar penuh, di atas bottom navigation)
  static const campaignNew = '/campaigns/new';
  static const campaignsArchived = '/campaigns/archived';
  static String campaignDetail(String id) => '/campaigns/$id';
  static String campaignEdit(String id) => '/campaigns/$id/edit';
  static String campaignLedger(String id) => '/campaigns/$id/ledger';
  static String campaignChat(String id) => '/campaigns/$id/chat';

  // Halaman konten (selalu berada di bawah sebuah campaign)
  static String contentNew(String campaignId) =>
      '/campaigns/$campaignId/content/new';
  static String contentDetail(String campaignId, String id) =>
      '/campaigns/$campaignId/content/$id';
  static String contentEdit(String campaignId, String id) =>
      '/campaigns/$campaignId/content/$id/edit';
}