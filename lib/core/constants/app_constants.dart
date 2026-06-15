class AppConstants {
  static const String appName = 'Openlib';
  
  // 主站点和镜像站点列表
  static const String baseUrl = 'https://annas-archive.org';
  static const List<String> mirrorSites = [
    'https://annas-archive.org',
    'https://annas-archive.li',
    'https://annas-archive.gs',
    'https://annas-archive.se',
  ];
  
  // IP 地址直连（当 DNS 解析失败时使用）
  static const Map<String, String> ipAddresses = {
    'annas-archive.org': '31.13.73.169',
    'annas-archive.li': '31.13.73.169',
    'annas-archive.gs': '31.13.73.169',
    'annas-archive.se': '31.13.73.169',
  };
  
  static const String defaultUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36';

  static const List<String> fileTypes = ['All', 'PDF', 'Epub', 'Cbr', 'Cbz'];

  static const Map<String, String> contentTypes = {
    'All': '',
    'Any Books': 'book_any',
    'Unknown Books': 'book_unknown',
    'Fiction Books': 'book_fiction',
    'Non-fiction Books': 'book_nonfiction',
    'Comic Books': 'book_comic',
    'Magazine': 'magazine',
    'Standards Document': 'standards_document',
    'Journal Article': 'journal_article',
  };

  static const Map<String, String> sortOptions = {
    'Most Relevant': '',
    'Newest': 'newest',
    'Oldest': 'oldest',
    'Largest': 'largest',
    'Smallest': 'smallest',
  };
}
