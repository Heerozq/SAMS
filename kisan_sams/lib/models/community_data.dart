class ForumPost {
  final String id;
  final String authorName;
  final String authorLocation;
  final String content;
  final String? imageUrl;
  final DateTime createdAt;
  final int likes;
  final int comments;
  final String category; // question, tip, success, help
  final bool isLiked;
  
  ForumPost({
    required this.id,
    required this.authorName,
    required this.authorLocation,
    required this.content,
    this.imageUrl,
    required this.createdAt,
    this.likes = 0,
    this.comments = 0,
    this.category = 'question',
    this.isLiked = false,
  });
  
  static List<ForumPost> getDemoPosts() {
    return [
      ForumPost(
        id: '1',
        authorName: 'Ramesh Patel',
        authorLocation: 'Ahmedabad, Gujarat',
        content: '🌾 किसान साथियों, इस साल गेहूं की नई किस्म HD-3226 लगाई है। 120 दिन में तैयार हो गई और उपज भी अच्छी मिली। आप भी try करें!\n\nWheat variety HD-3226 worked great for me this season!',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        likes: 45,
        comments: 12,
        category: 'success',
      ),
      ForumPost(
        id: '2',
        authorName: 'Suresh Kumar',
        authorLocation: 'Indore, MP',
        content: '❓ मेरी सोयाबीन की पत्तियों पर पीले धब्बे आ रहे हैं। क्या कोई बता सकता है यह कौनसा रोग है?\n\nYellow spots on soybean leaves - any idea what disease this is?',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        likes: 8,
        comments: 15,
        category: 'help',
      ),
      ForumPost(
        id: '3',
        authorName: 'Bhavna Sharma',
        authorLocation: 'Jaipur, Rajasthan',
        content: '💡 टिप: मिर्च में फल बड़े करने के लिए फूल आने पर 0:52:34 स्प्रे करें। मैंने किया और बहुत अच्छा result मिला!\n\nSpray 0:52:34 on chilli during flowering for bigger fruits.',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        likes: 67,
        comments: 23,
        category: 'tip',
      ),
      ForumPost(
        id: '4',
        authorName: 'Mahesh Yadav',
        authorLocation: 'Nashik, Maharashtra',
        content: '🧅 प्याज के भाव गिर गए हैं। क्या अभी बेचना चाहिए या स्टोर करके रखूं?\n\nOnion prices dropped. Should I sell now or store?',
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        likes: 23,
        comments: 31,
        category: 'question',
      ),
      ForumPost(
        id: '5',
        authorName: 'Anita Devi',
        authorLocation: 'Lucknow, UP',
        content: '🎉 खुशखबरी! PM Kisan की 16वीं किस्त आ गई। सभी किसान भाई अपना बैंक चेक करें।\n\nPM Kisan 16th installment released!',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        likes: 156,
        comments: 42,
        category: 'success',
      ),
    ];
  }
}

class Expert {
  final String id;
  final String name;
  final String title;
  final String organization;
  final String location;
  final String phone;
  final String? email;
  final String specialty;
  final double rating;
  final int consultations;
  final bool isAvailable;
  
  Expert({
    required this.id,
    required this.name,
    required this.title,
    required this.organization,
    required this.location,
    required this.phone,
    this.email,
    required this.specialty,
    this.rating = 4.5,
    this.consultations = 0,
    this.isAvailable = true,
  });
  
  static List<Expert> getDemoExperts() {
    return [
      Expert(
        id: '1',
        name: 'Dr. Rajesh Sharma',
        title: 'Senior Scientist',
        organization: 'KVK Ahmedabad',
        location: 'Ahmedabad, Gujarat',
        phone: '+91 79 2630 1234',
        email: 'rajesh@kvk-ahmedabad.in',
        specialty: 'Crop Science, Soil Health',
        rating: 4.8,
        consultations: 234,
      ),
      Expert(
        id: '2',
        name: 'Dr. Priya Patel',
        title: 'Plant Pathologist',
        organization: 'Gujarat Agricultural University',
        location: 'Anand, Gujarat',
        phone: '+91 2692 261 310',
        specialty: 'Plant Diseases, Pest Management',
        rating: 4.7,
        consultations: 189,
      ),
      Expert(
        id: '3',
        name: 'Shri Mohan Singh',
        title: 'Agriculture Officer',
        organization: 'District Agriculture Office',
        location: 'Rajkot, Gujarat',
        phone: '+91 281 244 5678',
        specialty: 'Government Schemes, Subsidies',
        rating: 4.5,
        consultations: 312,
      ),
      Expert(
        id: '4',
        name: 'Dr. Sunita Verma',
        title: 'Horticulture Expert',
        organization: 'KVK Surat',
        location: 'Surat, Gujarat',
        phone: '+91 261 255 9876',
        email: 'sunita@kvk-surat.in',
        specialty: 'Fruits, Vegetables, Floriculture',
        rating: 4.9,
        consultations: 156,
      ),
      Expert(
        id: '5',
        name: 'Dr. Amit Kumar',
        title: 'Soil Scientist',
        organization: 'ICAR Research Station',
        location: 'Vadodara, Gujarat',
        phone: '+91 265 234 1234',
        specialty: 'Soil Testing, Fertilizer Management',
        rating: 4.6,
        consultations: 98,
        isAvailable: false,
      ),
    ];
  }
}
