import 'package:flutter/material.dart';
import '../models/pengunjung.dart';
import '../services/api_service.dart';
import '../widgets/summary_header.dart';
import '../widgets/visitor_card.dart';

enum FilterStatus { semua, belumMasuk, sudahMasuk }

class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Pengunjung> _daftarPengunjung = [];
  bool _isInitialLoading = true;
  String? _errorMessage;

  String _searchQuery = '';
  FilterStatus _selectedFilter = FilterStatus.semua;
  final Set<int> _loadingIds = {};

  @override
  void initState() {
    super.initState();
    _fetchPengunjung();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPengunjung({bool showInitialLoader = true}) async {
    if (showInitialLoader) {
      setState(() {
        _isInitialLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final data = await ApiService.getPengunjung();
      if (!mounted) return;
      setState(() {
        _daftarPengunjung = data;
        _errorMessage = null;
        _isInitialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _handleCheckIn(Pengunjung pengunjung) async {
    if (_loadingIds.contains(pengunjung.id)) return;

    setState(() => _loadingIds.add(pengunjung.id));

    try {
      final updated = await ApiService.checkIn(pengunjung.id);
      if (!mounted) return;

      setState(() {
        final index = _daftarPengunjung.indexWhere((p) => p.id == pengunjung.id);
        if (index != -1) {
          _daftarPengunjung[index] = updated;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${updated.nama} berhasil check-in.'),
          backgroundColor: const Color(0xFF15803D),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loadingIds.remove(pengunjung.id));
      }
    }
  }

  List<Pengunjung> get _filteredPengunjung {
    return _daftarPengunjung.where((p) {
      final matchesSearch = p.nama
          .toLowerCase()
          .contains(_searchQuery.trim().toLowerCase());

      final matchesFilter = switch (_selectedFilter) {
        FilterStatus.semua => true,
        FilterStatus.belumMasuk => !p.sudahCheckIn,
        FilterStatus.sudahMasuk => p.sudahCheckIn,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final total = _daftarPengunjung.length;
    final sudahMasuk = _daftarPengunjung.where((p) => p.sudahCheckIn).length;
    final belumMasuk = total - sudahMasuk;
    final filtered = _filteredPengunjung;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'GateFlow',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade200, height: 1),
        ),
      ),
      body: _buildBody(total, sudahMasuk, belumMasuk, filtered),
    );
  }

  Widget _buildBody(
    int total,
    int sudahMasuk,
    int belumMasuk,
    List<Pengunjung> filtered,
  ) {
    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded, size: 56, color: Colors.red.shade400),
              const SizedBox(height: 16),
              const Text(
                'Gagal Memuat Data',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _fetchPengunjung(),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _fetchPengunjung(showInitialLoader: false),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SummaryHeader(
                    total: total,
                    sudahMasuk: sudahMasuk,
                    belumMasuk: belumMasuk,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Cari nama pengunjung...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildFilterChip('Semua', FilterStatus.semua),
                      _buildFilterChip('Belum Masuk', FilterStatus.belumMasuk),
                      _buildFilterChip('Sudah Masuk', FilterStatus.sudahMasuk),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_search_outlined,
                        size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      'Tidak ada pengunjung yang cocok.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = filtered[index];
                    return VisitorCard(
                      pengunjung: item,
                      isLoading: _loadingIds.contains(item.id),
                      onCheckIn: () => _handleCheckIn(item),
                    );
                  },
                  childCount: filtered.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, FilterStatus status) {
    final isSelected = _selectedFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedFilter = status),
      selectedColor: const Color(0xFF0F172A),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF334155),
        fontWeight: FontWeight.w500,
      ),
      backgroundColor: Colors.white,
      side: BorderSide(color: Colors.grey.shade300),
      showCheckmark: false,
    );
  }
}