import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../models/property.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/home_hero_header.dart';
import '../../widgets/home_property_tile.dart';
import '../../widgets/state_views.dart';
import 'explore_filter_sheet.dart';
import 'search_sheet.dart';

/// Beranda pencarian kos untuk penyewa, dipakai di dalam shell.
///
/// Foto kepala penuh lebar, dua deretan kartu horizontal, dan favorit yang
/// disimpan lokal (kontrak API belum menyediakan endpoint favorit).
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _scrollController = ScrollController();

  /// Foto kepala diambil sekali dari hasil pertama agar tidak berganti
  /// setiap kali pengguna mengetik di pencarian.
  String? _heroCover;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final catalog = context.read<CatalogProvider>();
      catalog.loadFacilities();
      if (catalog.items.isEmpty) catalog.search();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      context.read<CatalogProvider>().loadMore();
    }
  }

  Future<void> _openFilter() async {
    final catalog = context.read<CatalogProvider>();
    final result = await showModalBottomSheet<PropertyFilter>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: catalog,
        child: ExploreFilterSheet(current: catalog.filter),
      ),
    );
    if (result != null) catalog.applyFilter(result);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final firstName = user?.fullName.split(' ').first ?? 'Pencari kos';

    if (_heroCover == null && catalog.items.isNotEmpty) {
      _heroCover = catalog.items.first.coverImageUrl;
    }

    return Scaffold(
      // Abu muda mengikuti rujukan: kartu putih perlu kontras dengan latar.
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: catalog.refresh,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: HomeHeroHeader(
                  firstName: firstName,
                  city: catalog.filter.city,
                  coverUrl: _heroCover,
                  query: catalog.query,
                  filterCount: catalog.filter.activeCount,
                  avatarUrl: user?.avatarUrl,
                  initials: user?.initials ?? '?',
                  onSearch: () => SearchSheet.open(context, catalog.query),
                  onFilter: _openFilter,
                  onProfile: () => context.push('/tenant/profile'),
                ),
              ),
              ..._content(catalog),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(CatalogProvider catalog) {
    if (catalog.loading && catalog.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingView(message: I18n.t('explore.loading')),
        ),
      ];
    }
    if (catalog.error != null && catalog.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorState(message: catalog.error!, onRetry: catalog.search),
        ),
      ];
    }
    if (catalog.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            title: I18n.t('explore.emptyTitle'),
            description: I18n.t('explore.emptyDesc'),
            icon: Icons.search_off,
            action: catalog.filter.isActive
                ? OutlinedButton(
                    onPressed: catalog.resetFilter,
                    child: Text(I18n.t('explore.clearFilter')),
                  )
                : null,
          ),
        ),
      ];
    }

    final width = MediaQuery.sizeOf(context).width;
    // Satu kartu hampir memenuhi lebar layar dan kartu berikutnya menyembul
    // di kanan, seperti komposisi pada rujukan visual.
    final tileWidth = (width - 40) * 0.86;
    final discover = catalog.items.reversed.toList();

    return [
      SliverToBoxAdapter(
        child: _sectionTitle(
          I18n.t('explore.bestOffers'),
          action: TextButton(
            onPressed: () => SearchSheet.open(context, catalog.query),
            child: Text(I18n.t('explore.seeAll')),
          ),
        ),
      ),
      SliverToBoxAdapter(child: _row(catalog.items, tileWidth)),
      SliverToBoxAdapter(child: _sectionTitle(I18n.t('explore.discover'))),
      SliverToBoxAdapter(child: _row(discover, tileWidth)),
      SliverToBoxAdapter(child: _loadMore(catalog)),
      const SliverToBoxAdapter(child: SizedBox(height: 28)),
    ];
  }

  Widget _sectionTitle(String label, {Widget? action}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, action == null ? 20 : 12, action == null ? 10 : 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppFonts.title(17, weight: FontWeight.w700)),
          ),
          ?action,
        ],
      ),
    );
  }

  Widget _row(List<PropertyItem> items, double tileWidth) {
    return SizedBox(
      // Tinggi kartu dihitung di widget-nya supaya rasio foto dan teks
      // tidak bisa berbeda dengan tinggi deretan.
      height: HomePropertyTile.heightFor(tileWidth),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final property = items[index];
          return HomePropertyTile(
            property: property,
            width: tileWidth,
            onTap: () => context.push('/properties/${property.id}'),
          );
        },
      ),
    );
  }

  Widget _loadMore(CatalogProvider catalog) {
    if (!catalog.hasMore) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Center(
        child: catalog.loadingMore
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : OutlinedButton(
                onPressed: catalog.loadMore,
                child: Text(I18n.t('explore.loadMore')),
              ),
      ),
    );
  }
}
