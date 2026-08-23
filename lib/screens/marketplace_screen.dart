import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../utils/theme.dart';
import 'product_detail_screen.dart';
import 'auth_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  final Customer? customer;
  final Function(Customer) onCustomerCreated;
  const MarketplaceScreen({super.key, this.customer, required this.onCustomerCreated});
  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  List<Category> _categories = [];
  List<Product> _products = [];
  List<Product> _filtered = [];
  String? _selectedCat;
  bool _loading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final cats = await DatabaseService.getCategories();
    final prods = await DatabaseService.getProducts();
    setState(() {
      _categories = cats;
      _products = prods;
      _filtered = prods;
      _loading = false;
    });
  }

  void _filter(String? catId) {
    setState(() {
      _selectedCat = catId;
      _filtered = catId == null ? _products : _products.where((p) => p.categoryId == catId).toList();
    });
  }

  void _search(String q) {
    setState(() {
      _filtered = q.isEmpty
        ? (_selectedCat == null ? _products : _products.where((p) => p.categoryId == _selectedCat).toList())
        : _products.where((p) => p.nom.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KoloPay', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Achetez petit à petit',
                style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7)),
              ),
            ),
          ),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: _search,
                      decoration: InputDecoration(
                        hintText: 'Rechercher un article...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _chip('Tout', null),
                        ..._categories.map((c) => _chip('${c.emoji} ${c.nom}', c.id)).toList(),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _productCard(_filtered[i]),
                      childCount: _filtered.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
    );
  }

  Widget _chip(String label, String? catId) {
    final selected = _selectedCat == catId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => _filter(selected ? null : catId),
        selectedColor: KoloTheme.primary,
        labelStyle: TextStyle(color: selected ? Colors.white : KoloTheme.textDark, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: selected ? KoloTheme.primary : Colors.grey.shade300),
      ),
    );
  }

  Widget _productCard(Product p) {
    return GestureDetector(
      onTap: () async {
        if (widget.customer == null) {
          final c = await Navigator.push<Customer>(context,
            MaterialPageRoute(builder: (_) => const AuthScreen()));
          if (c != null) widget.onCustomerCreated(c);
        }
        if (!mounted) return;
        if (widget.customer != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p, customer: widget.customer!)));
        }
      },
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: KoloTheme.bgLight,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: p.imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.network(p.imageUrl, fit: BoxFit.cover),
                    )
                  : const Icon(Icons.inventory_2_outlined, size: 56, color: KoloTheme.primaryLight),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.nom, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('${p.prixUsd.toStringAsFixed(0)} \$',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: KoloTheme.primary)),
                  const SizedBox(height: 2),
                  Text('dès ${_calcMin(p.prixUsd)} \$/jour',
                    style: TextStyle(fontSize: 11, color: Colors.green.shade700, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _calcMin(double prix) {
    final daily = prix / 30; // 30 jours minimum
    return daily.toStringAsFixed(daily < 1 ? 1 : 0);
  }
}
