class GovtScheme {
  final String id;
  final String name;
  final String nameHi;
  final String description;
  final String descriptionHi;
  final String category; // Subsidy, Insurance, Loan, Equipment
  final String url;
  
  // Eligibility criteria
  final List<String> applicableStates; // Empty means all states
  final double maxLandArea; // In acres. null means no limit
  final List<String> applicableCrops; // list of crop IDs, empty means all
  
  const GovtScheme({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.description,
    required this.descriptionHi,
    required this.category,
    required this.url,
    this.applicableStates = const [],
    this.maxLandArea = double.infinity,
    this.applicableCrops = const [],
  });

  static List<GovtScheme> get defaultSchemes => const [
    GovtScheme(
      id: 'pm_kisan',
      name: 'PM-KISAN Samman Nidhi',
      nameHi: 'पीएम-किसान सम्मान निधि',
      description: 'Provides income support of ₹6,000 per year in three equal installments to all landholding farmer families.',
      descriptionHi: 'प्रति वर्ष ₹6,000 की आय सहायता सभी भूमिधारक किसान परिवारों को तीन समान किश्तों में दी जाती है।',
      category: 'Subsidy',
      url: 'https://pmkisan.gov.in/',
      maxLandArea: 5.0, // Originally up to 2 hectares (5 acres), now expanded, but using 5 for logic demo
    ),
    GovtScheme(
      id: 'pmfby',
      name: 'PM Fasal Bima Yojana (PMFBY)',
      nameHi: 'पीएम फसल बीमा योजना (PMFBY)',
      description: 'Comprehensive crop insurance scheme from pre-sowing to post-harvest losses against natural non-preventable risks.',
      descriptionHi: 'प्राकृतिक गैर-रोकथाम योग्य जोखिमों के खिलाफ पूर्व-बुवाई से लेकर फसल कटाई के बाद के नुकसान तक व्यापक फसल बीमा योजना।',
      category: 'Insurance',
      url: 'https://pmfby.gov.in/',
    ),
    GovtScheme(
      id: 'kisancard',
      name: 'Kisan Credit Card (KCC)',
      nameHi: 'किसान क्रेडिट कार्ड (KCC)',
      description: 'Provides adequate and timely credit support from the banking system to farmers for short term crop loans at 4% interest.',
      descriptionHi: '4% ब्याज पर लघु अवधि के फसल ऋण के लिए किसानों को बैंकिंग प्रणाली से पर्याप्त और समय पर ऋण सहायता प्रदान करता है।',
      category: 'Loan',
      url: 'https://www.myscheme.gov.in/schemes/kcc',
    ),
    GovtScheme(
      id: 'smam',
      name: 'Sub Mission on Agricultural Mechanization (SMAM)',
      nameHi: 'कृषि यंत्रीकरण पर उप-मिशन (SMAM)',
      description: 'Provides 50-80% subsidy for purchasing agricultural equipment like tractors, tillers, and harvesters.',
      descriptionHi: 'ट्रैक्टर, टिलर और हार्वेस्टर जैसे कृषि उपकरणों की खरीद के लिए 50-80% सब्सिडी प्रदान करता है।',
      category: 'Equipment',
      url: 'https://agrimachinery.nic.in/',
    ),
    GovtScheme(
      id: 'pmksy_drip',
      name: 'PM Krishi Sinchayee Yojana - Micro Irrigation',
      nameHi: 'पीएम कृषि सिंचाई योजना - सूक्ष्म सिंचाई',
      description: 'Subsidy scheme (up to 55%) for installing Drip and Sprinkler irrigation systems to save water.',
      descriptionHi: 'पानी बचाने के लिए ड्रिप और स्प्रिंकलर सिंचाई प्रणाली स्थापित करने के लिए सब्सिडी योजना (55% तक)।',
      category: 'Subsidy',
      url: 'https://pmksy.gov.in/',
    ),
  ];
}
