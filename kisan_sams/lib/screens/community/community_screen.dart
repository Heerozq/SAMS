import 'package:flutter/material.dart';
import '../../models/community_data.dart';
import '../schemes/schemes_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<ForumPost> _posts = ForumPost.getDemoPosts();
  String _selectedCategory = 'all';
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SchemesScreen()),
              );
            },
            icon: const Icon(Icons.account_balance, color: Color(0xFF00D68F), size: 18),
            label: const Text('Govt Schemes', style: TextStyle(color: Color(0xFF00D68F))),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF00D68F),
          labelColor: const Color(0xFF00D68F),
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(icon: Icon(Icons.forum), text: 'Forum'),
            Tab(icon: Icon(Icons.people), text: 'Experts'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildForumTab(),
          _buildExpertsTab(),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _showNewPostDialog,
              backgroundColor: const Color(0xFF00D68F),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('New Post', style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }
  
  Widget _buildForumTab() {
    final filteredPosts = _selectedCategory == 'all'
        ? _posts
        : _posts.where((p) => p.category == _selectedCategory).toList();
    
    return Column(
      children: [
        // Category Filter
        Container(
          height: 40,
          margin: const EdgeInsets.all(12),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildCategoryChip('all', 'All', Icons.grid_view),
              _buildCategoryChip('question', 'Questions', Icons.help_outline),
              _buildCategoryChip('tip', 'Tips', Icons.lightbulb_outline),
              _buildCategoryChip('success', 'Success', Icons.celebration),
              _buildCategoryChip('help', 'Need Help', Icons.sos),
            ],
          ),
        ),
        
        // Posts List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: filteredPosts.length,
            itemBuilder: (context, index) {
              return _buildPostCard(filteredPosts[index]);
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildCategoryChip(String category, String label, IconData icon) {
    final isSelected = _selectedCategory == category;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = category),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00D68F) : const Color(0xFF1A1F38),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.white54),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPostCard(ForumPost post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF00D68F).withOpacity(0.2),
                child: Text(
                  post.authorName[0],
                  style: const TextStyle(
                    color: Color(0xFF00D68F),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${post.authorLocation} • ${_getTimeAgo(post.createdAt)}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              _buildCategoryBadge(post.category),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Content
          Text(
            post.content,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          
          const SizedBox(height: 12),
          
          // Actions
          Row(
            children: [
              _buildActionButton(
                icon: post.isLiked ? Icons.favorite : Icons.favorite_border,
                label: post.likes.toString(),
                color: post.isLiked ? const Color(0xFFFF6B6B) : Colors.white54,
              ),
              const SizedBox(width: 16),
              _buildActionButton(
                icon: Icons.comment_outlined,
                label: post.comments.toString(),
                color: Colors.white54,
              ),
              const Spacer(),
              Icon(Icons.share_outlined, size: 18, color: Colors.white.withOpacity(0.5)),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildCategoryBadge(String category) {
    final config = {
      'question': {'color': const Color(0xFF00B4D8), 'icon': Icons.help_outline},
      'tip': {'color': const Color(0xFFFF9F1C), 'icon': Icons.lightbulb_outline},
      'success': {'color': const Color(0xFF00D68F), 'icon': Icons.celebration},
      'help': {'color': const Color(0xFFFF6B6B), 'icon': Icons.sos},
    };
    
    final color = config[category]?['color'] as Color? ?? Colors.grey;
    final icon = config[category]?['icon'] as IconData? ?? Icons.circle;
    
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: color),
    );
  }
  
  Widget _buildActionButton({required IconData icon, required String label, required Color color}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
  
  Widget _buildExpertsTab() {
    final experts = Expert.getDemoExperts();
    
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: experts.length,
      itemBuilder: (context, index) {
        return _buildExpertCard(experts[index]);
      },
    );
  }
  
  Widget _buildExpertCard(Expert expert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(12),
        border: expert.isAvailable
            ? Border.all(color: const Color(0xFF00D68F).withOpacity(0.3))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF00D68F).withOpacity(0.2),
                child: Text(
                  expert.name.split(' ').map((n) => n[0]).take(2).join(),
                  style: const TextStyle(
                    color: Color(0xFF00D68F),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            expert.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: expert.isAvailable
                                ? const Color(0xFF00D68F).withOpacity(0.2)
                                : Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            expert.isAvailable ? 'Available' : 'Busy',
                            style: TextStyle(
                              color: expert.isAvailable ? const Color(0xFF00D68F) : Colors.grey,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${expert.title}, ${expert.organization}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Specialty
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF00B4D8).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              expert.specialty,
              style: const TextStyle(
                color: Color(0xFF00B4D8),
                fontSize: 11,
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Stats & Contact
          Row(
            children: [
              Icon(Icons.star, size: 16, color: const Color(0xFFFF9F1C)),
              const SizedBox(width: 4),
              Text(
                expert.rating.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(width: 12),
              Icon(Icons.people_outline, size: 16, color: Colors.white.withOpacity(0.5)),
              const SizedBox(width: 4),
              Text(
                '${expert.consultations} consultations',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _showContactDialog(expert),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D68F),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.call, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text('Contact', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  void _showContactDialog(Expert expert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F38),
        title: Text('Contact ${expert.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildContactRow(Icons.phone, expert.phone),
            if (expert.email != null) _buildContactRow(Icons.email, expert.email!),
            _buildContactRow(Icons.location_on, expert.location),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.call, size: 16),
            label: const Text('Call Now'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D68F)),
          ),
        ],
      ),
    );
  }
  
  Widget _buildContactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF00D68F)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
  
  void _showNewPostDialog() {
    final controller = TextEditingController();
    String category = 'question';
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1F38),
          title: const Text('New Post'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Selection
                const Text('Category', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    _buildDialogChip('question', 'Question', category, (c) => setState(() => category = c)),
                    _buildDialogChip('tip', 'Tip', category, (c) => setState(() => category = c)),
                    _buildDialogChip('success', 'Success', category, (c) => setState(() => category = c)),
                    _buildDialogChip('help', 'Need Help', category, (c) => setState(() => category = c)),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  maxLines: 5,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Share your experience, ask a question...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    filled: true,
                    fillColor: const Color(0xFF0A0E21),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  this.setState(() {
                    _posts.insert(0, ForumPost(
                      id: DateTime.now().toString(),
                      authorName: 'You',
                      authorLocation: 'Your Location',
                      content: controller.text,
                      createdAt: DateTime.now(),
                      category: category,
                    ));
                  });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D68F)),
              child: const Text('Post', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDialogChip(String value, String label, String selected, Function(String) onSelect) {
    final isSelected = value == selected;
    return GestureDetector(
      onTap: () => onSelect(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00D68F) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF00D68F) : Colors.white30,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
  
  String _getTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}
