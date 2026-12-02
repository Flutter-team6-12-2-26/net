import 'package:flutter/material.dart';

class NewsOutlet {
  final String id;
  final String name;
  final String shortName;
  final String category;
  final String description;
  final String phone;
  final String email;
  final String website;
  final String logoUrl;
  final String? telegram;
  final String? youtube;
  final Color accentColor;
  final List<String> matchKeywords;

  const NewsOutlet({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
    required this.description,
    required this.phone,
    required this.email,
    required this.website,
    required this.logoUrl,
    this.telegram,
    this.youtube,
    required this.accentColor,
    required this.matchKeywords,
  });
}

class NewsOutlets {
  NewsOutlets._();

  static const List<NewsOutlet> all = [
    NewsOutlet(
      id: 'kampuchea_thmey',
      name: 'កម្ពុជាថ្មី',
      shortName: 'កថ្មី',
      category: 'ព័ត៌មានជាតិ',
      description: 'សារព័ត៌មានកម្ពុជាថ្មី ផ្តល់ព័ត៌មានជាតិ សេដ្ឋកិច្ច សង្គម និងវប្បធម៌។',
      phone: '023 998 889',
      email: 'info@kampucheathmey.com',
      website: 'https://www.kampucheathmey.com',
      logoUrl: 'https://net-tgrv.onrender.com/logo?domain=kampucheathmey.com',
      telegram: 'https://t.me/kampucheathmeydaily',
      youtube: 'https://www.youtube.com/@TVKampucheaThmey',
      accentColor: Color(0xFF032EA1),
      matchKeywords: ['កម្ពុជាថ្មី', 'kampuchea thmey', 'kampucheathmey'],
    ),
    NewsOutlet(
      id: 'fresh_news',
      name: 'Fresh News',
      shortName: 'FN',
      category: 'ទាន់ហេតុការណ៍',
      description: 'បណ្តាញព័ត៌មាន Fresh News រាយការណ៍ព័ត៌មានទាន់ហេតុការណ៍ ២៤ ម៉ោង។',
      phone: '012 933 666',
      email: 'info@freshnewsasia.com',
      website: 'https://www.freshnewsasia.com',
      logoUrl: 'https://net-tgrv.onrender.com/logo?domain=freshnewsasia.com',
      telegram: 'https://t.me/freshnewsasia',
      youtube: 'https://www.youtube.com/@freshnewsvideo',
      accentColor: Color(0xFFE00025),
      matchKeywords: ['fresh news', 'freshnews', 'freshnewsvideo'],
    ),
    NewsOutlet(
      id: 'dap_news',
      name: 'ដើមអម្ពិល (DAP)',
      shortName: 'DAP',
      category: 'ព័ត៌មានជាតិ',
      description: 'មជ្ឈមណ្ឌលព័ត៌មានដើមអម្ពិល ផ្សព្វផ្សាយព័ត៌មានទូទៅ និងអត្ថបទវិភាគ។',
      phone: '012 889 966',
      email: 'contact@dap-news.com',
      website: 'https://dap-news.com',
      logoUrl: 'https://net-tgrv.onrender.com/logo?domain=dap-news.com',
      telegram: 'https://t.me/dapnews',
      accentColor: Color(0xFF0F766E),
      matchKeywords: ['ដើមអម្ពិល', 'dap'],
    ),
    NewsOutlet(
      id: 'pnn_news',
      name: 'ទូរទស្សន៍ PNN',
      shortName: 'PNN',
      category: 'ទូរទស្សន៍ & វីដេអូ',
      description: 'ស្ថានីយទូរទស្សន៍ PNN ផ្សាយព័ត៌មាន និងកម្មវិធីវីដេអូទាន់សម័យ។',
      phone: '023 900 500',
      email: 'news@pnn.com.kh',
      website: 'https://www.pnn.com.kh',
      logoUrl: 'https://net-tgrv.onrender.com/logo?domain=pnn.com.kh',
      youtube: 'https://www.youtube.com/@PNNTVNEWSOFFICIAL',
      accentColor: Color(0xFF1D4ED8),
      matchKeywords: ['pnn'],
    ),
    NewsOutlet(
      id: 'camboja',
      name: 'ខេមបូចា',
      shortName: 'CJ',
      category: 'សារព័ត៌មានឯករាជ្យ',
      description: 'សមាគមសម្ព័ន្ធអ្នកសារព័ត៌មានកម្ពុជា (CamboJA) ផ្តោតលើព័ត៌មានស៊ើបអង្កេត។',
      phone: '023 900 489',
      email: 'editor@cambojanews.com',
      website: 'https://cambojanews.com',
      logoUrl: 'https://net-tgrv.onrender.com/logo?domain=cambojanews.com',
      accentColor: Color(0xFF4338CA),
      matchKeywords: ['ខេមបូចា', 'camboja'],
    ),
    NewsOutlet(
      id: 'voa_khmer',
      name: 'VOA ខ្មែរ',
      shortName: 'VOA',
      category: 'ជាតិ & អន្តរជាតិ',
      description: 'វិទ្យុសំឡេងសហរដ្ឋអាមេរិក (VOA Khmer) ផ្សាយព័ត៌មានជាតិ និងពិភពលោក។',
      phone: '023 216 942',
      email: 'khmer@voanews.com',
      website: 'https://khmer.voanews.com',
      logoUrl: 'https://net-tgrv.onrender.com/logo?domain=voanews.com',
      youtube: 'https://www.youtube.com/@VOAKhmer',
      accentColor: Color(0xFF0369A1),
      matchKeywords: ['voa'],
    ),
    NewsOutlet(
      id: 'bbc',
      name: 'BBC ព័ត៌មាន',
      shortName: 'BBC',
      category: 'អន្តរជាតិ',
      description: 'សារព័ត៌មានអន្តរជាតិ BBC ផ្នែកសេដ្ឋកិច្ច បច្ចេកវិទ្យា កីឡា និងពិភពលោក។',
      phone: '+44 20 7765 0100',
      email: 'haveyoursay@bbc.co.uk',
      website: 'https://www.bbc.com/news',
      logoUrl: 'https://net-tgrv.onrender.com/logo?domain=bbc.com',
      accentColor: Color(0xFFB91C1C),
      matchKeywords: ['bbc'],
    ),
  ];
}
