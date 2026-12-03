import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/govt_scheme.dart';
import '../../providers/farm_profile_provider.dart';

class SchemesScreen extends StatelessWidget {
  const SchemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Government Schemes'),
        backgroundColor: const Color(0xFF0A0E21),
      ),
      body: Consumer<FarmProfileProvider>(
        builder: (context, profileProvider, _) {
          final profile = profileProvider.profile;
          final allSchemes = GovtScheme.defaultSchemes;
          
          // Basic filtering logic based on Farm Profile
          final matchedSchemes = allSchemes.where((scheme) {
            if (profile == null) return true;
            if ((profile.landAreaAcres ?? 0) > scheme.maxLandArea) return false;
            if (scheme.applicableStates.isNotEmpty && !scheme.applicableStates.contains(profile.state)) return false;
            return true;
          }).toList();

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF00D68F).withOpacity(0.2), const Color(0xFF00B4D8).withOpacity(0.1)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF00D68F).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified, color: Color(0xFF00D68F), size: 40),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Matched For You',
                            style: TextStyle(
                              color: Color(0xFF00D68F),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            profile != null 
                              ? 'Based on your ${profile.landAreaAcres ?? 0} acre farm in ${profile.state}'
                              : 'Complete your farm profile for better matches',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: matchedSchemes.length,
                  itemBuilder: (context, index) {
                    final scheme = matchedSchemes[index];
                    return _buildSchemeCard(context, scheme);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSchemeCard(BuildContext context, GovtScheme scheme) {
    Color categoryColor;
    IconData categoryIcon;
    
    switch (scheme.category) {
      case 'Subsidy':
        categoryColor = const Color(0xFF00D68F);
        categoryIcon = Icons.account_balance_wallet;
        break;
      case 'Insurance':
        categoryColor = const Color(0xFF00B4D8);
        categoryIcon = Icons.shield;
        break;
      case 'Loan':
        categoryColor = const Color(0xFFFF9F1C);
        categoryIcon = Icons.monetization_on;
        break;
      case 'Equipment':
        categoryColor = const Color(0xFFFF6B6B);
        categoryIcon = Icons.agriculture;
        break;
      default:
        categoryColor = Colors.white;
        categoryIcon = Icons.info;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(categoryIcon, color: categoryColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: categoryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          scheme.category,
                          style: TextStyle(color: categoryColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        scheme.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scheme.description,
                        style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  scheme.maxLandArea != double.infinity 
                      ? 'Up to ${scheme.maxLandArea} acres'
                      : 'All land sizes',
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                ),
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Opening ${scheme.url}...'), backgroundColor: categoryColor),
                    );
                  },
                  child: Text(
                    'Apply Now',
                    style: TextStyle(color: categoryColor, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
