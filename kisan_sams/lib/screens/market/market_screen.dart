import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/market_data.dart';
import '../../services/market_service.dart';
import '../../providers/market_provider.dart';
import '../../models/price_alert.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String _selectedState = 'Gujarat';
  String _searchQuery = '';
  List<MarketPrice> _prices = [];
  bool _isLoading = true;
  bool _isLive = false;
  
  final List<String> _states = [
    'Gujarat',
    'Maharashtra',
    'Rajasthan',
    'Madhya Pradesh',
    'Uttar Pradesh',
    'Punjab',
    'Haryana',
    'Karnataka',
  ];

  @override
  void initState() {
    super.initState();
    _fetchPrices();
  }

  Future<void> _fetchPrices() async {
    setState(() => _isLoading = true);
    
    // Try live API first
    final livePrices = await MarketService.fetchPrices(
      state: _selectedState,
      limit: 10,
    );
    
    if (livePrices.isNotEmpty) {
      setState(() {
        _prices = livePrices;
        _isLive = true;
        _isLoading = false;
      });
    } else {
      // Fallback to demo data
      setState(() {
        _prices = MarketPrice.getDemoPrices(_selectedState);
        _isLive = false;
        _isLoading = false;
      });
    }

    if (mounted) {
      context.read<MarketProvider>().checkPriceAlerts(_prices);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filteredPrices = _prices.where((p) => 
      p.cropName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      p.cropNameHi.contains(_searchQuery)
    ).toList();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.market),
        actions: [
          // Live/Demo indicator
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _isLive 
                  ? const Color(0xFF00D68F).withOpacity(0.2) 
                  : Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isLive ? Icons.cloud_done : Icons.cloud_off,
                  size: 14,
                  color: _isLive ? const Color(0xFF00D68F) : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  _isLive ? 'Live' : 'Demo',
                  style: TextStyle(
                    fontSize: 11,
                    color: _isLive ? const Color(0xFF00D68F) : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => _showActiveAlertsDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchPrices,
          ),
        ],
      ),
      body: Column(
        children: [
          // State Selection
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _states.length,
              itemBuilder: (context, index) {
                final state = _states[index];
                final isSelected = state == _selectedState;
                
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedState = state);
                    _fetchPrices();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? const Color(0xFF00D68F) 
                          : const Color(0xFF1A1F38),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: isSelected 
                            ? const Color(0xFF00D68F) 
                            : Colors.transparent,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      state,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search crop...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.4)),
                filled: true,
                fillColor: const Color(0xFF1A1F38),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          
          // Data source info
          if (_isLive && _prices.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 12, color: Colors.white.withOpacity(0.4)),
                  const SizedBox(width: 6),
                  Text(
                    'Source: data.gov.in (Agmarknet) • ${_prices.first.date.day}/${_prices.first.date.month}/${_prices.first.date.year}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          
          // Price List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00D68F)),
                  )
                : filteredPrices.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.store, size: 60, color: Colors.white.withOpacity(0.3)),
                            const SizedBox(height: 16),
                            Text(
                              'No prices found',
                              style: TextStyle(color: Colors.white.withOpacity(0.5)),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchPrices,
                        color: const Color(0xFF00D68F),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredPrices.length,
                          itemBuilder: (context, index) {
                            final price = filteredPrices[index];
                            return _buildPriceCard(price);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPriceCard(MarketPrice price) {
    final isUp = price.changePercent > 0;
    final showChange = price.changePercent != 0;
    final changeColor = isUp ? const Color(0xFF00D68F) : const Color(0xFFFF6B6B);
    
    return GestureDetector(
      onTap: () => _showSetAlertDialog(context, price),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Crop Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF00D68F).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(price.icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 14),
          
          // Crop Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  price.cropName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  price.cropNameHi,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                if (price.variety != null && price.variety != price.cropName)
                  Text(
                    '${price.variety} • ${price.mandi}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                else
                  Text(
                    price.mandi,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          
          // Price & Change
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${price.price}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              if (showChange)
                Row(
                  children: [
                    Icon(
                      isUp ? Icons.trending_up : Icons.trending_down,
                      color: changeColor,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${isUp ? '+' : ''}${price.changePercent.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: changeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              Text(
                'Min: ₹${price.minPrice} - Max: ₹${price.maxPrice}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  void _showSetAlertDialog(BuildContext context, MarketPrice price) {
    final targetController = TextEditingController(text: price.price.toString());
    bool isAbove = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1A1F38),
              title: Text('Set Alert: ${price.cropName}', style: const TextStyle(color: Colors.white)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Current: ₹${price.price} in ${price.mandi}', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('Above', style: TextStyle(color: Colors.white, fontSize: 13)),
                          value: true,
                          groupValue: isAbove,
                          activeColor: const Color(0xFF00D68F),
                          onChanged: (val) => setState(() => isAbove = val!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('Below', style: TextStyle(color: Colors.white, fontSize: 13)),
                          value: false,
                          groupValue: isAbove,
                          activeColor: const Color(0xFFFF6B6B),
                          onChanged: (val) => setState(() => isAbove = val!),
                        ),
                      ),
                    ],
                  ),
                  TextField(
                    controller: targetController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Target Price (₹)',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                ),
                ElevatedButton(
                  onPressed: () {
                    final target = double.tryParse(targetController.text);
                    if (target != null && target > 0) {
                      final alert = PriceAlert(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        cropName: price.cropName,
                        market: price.mandi,
                        targetPrice: target,
                        isAbove: isAbove,
                      );
                      context.read<MarketProvider>().addAlert(alert);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Price alert set!'), backgroundColor: Color(0xFF00D68F)),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D68F)),
                  child: const Text('Save', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  void _showActiveAlertsDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1F38),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            return Consumer<MarketProvider>(
              builder: (context, provider, _) {
                final alerts = provider.alerts;
                return Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(16),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const Text('Price Alerts', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    if (alerts.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text('No active price alerts.\nTap a crop card to set one!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white54),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: alerts.length,
                          itemBuilder: (context, index) {
                            final alert = alerts[index];
                            return ListTile(
                              leading: Icon(
                                alert.isAbove ? Icons.trending_up : Icons.trending_down,
                                color: alert.isAbove ? const Color(0xFF00D68F) : const Color(0xFFFF6B6B),
                              ),
                              title: Text('${alert.cropName} (${alert.market})', style: const TextStyle(color: Colors.white)),
                              subtitle: Text('Alert when price is ${alert.isAbove ? 'above' : 'below'} ₹${alert.targetPrice}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Switch(
                                    value: alert.isActive,
                                    activeColor: const Color(0xFF00D68F),
                                    onChanged: (val) => provider.toggleAlert(alert.id, val),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.white54),
                                    onPressed: () => provider.deleteAlert(alert.id),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
