import 'package:flutter/material.dart';
import '../controllers/stock_controller.dart';
import '../models/product.dart';
import '../models/stock_event.dart';
import '../widgets/stock_card.dart';

final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StockController _controller = StockController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSelectProduct(int index) {
    setState(() => _controller.selectProduct(index));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0D0D1A) : const Color(0xFFF0F4FF),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: const Color(0xFF6C63FF),
            elevation: 0,
            actions: [
              ValueListenableBuilder<ThemeMode>(
                valueListenable: themeNotifier,
                builder: (context, mode, _) {
                  return GestureDetector(
                    onTap: () {
                      themeNotifier.value = mode == ThemeMode.light
                          ? ThemeMode.dark
                          : ThemeMode.light;
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 16, top: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            mode == ThemeMode.light
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            mode == ThemeMode.light ? 'Oscuro' : 'Claro',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9D8DF1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.inventory_2_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF6EE7B7),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Stream activo',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Contador de Stock',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const Text(
                          'Inventario en tiempo real con StreamController',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: StreamBuilder<Product>(
              stream: _controller.stockStream,
              initialData: _controller.currentProduct,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}',
                        style: const TextStyle(color: Color(0xFFEF4444))),
                  );
                }

                final product = snapshot.data!;

                return Column(
                  children: [
                    const SizedBox(height: 16),
                    _ProductSelector(
                      products: _controller.products,
                      selectedIndex: _controller.selectedIndex,
                      onSelect: _onSelectProduct,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),
                    StockCard(
                      key: ValueKey(product.name),
                      product: product,
                      maxStock: StockController.maxStock,
                    ),
                    const SizedBox(height: 12),
                    _StatsRow(
                      maxStock: StockController.maxStock,
                      totalSold: product.totalSold,
                      totalRestocked: product.totalRestocked,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _ActionButton(
                                  label: 'Vender',
                                  sublabel: '−1 unidad',
                                  icon: Icons.shopping_bag_outlined,
                                  color: const Color(0xFFEF4444),
                                  bgColor: isDark
                                      ? const Color(0xFF2A1A1A)
                                      : const Color(0xFFFEF2F2),
                                  enabled: product.stock > 0,
                                  isDark: isDark,
                                  onPressed: product.stock > 0
                                      ? _controller.sell
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _ActionButton(
                                  label: 'Reabastecer',
                                  sublabel: '+1 unidad',
                                  icon: Icons.add_circle_outline_rounded,
                                  color: const Color(0xFF6C63FF),
                                  bgColor: isDark
                                      ? const Color(0xFF1A1A2E)
                                      : const Color(0xFFF0EFFF),
                                  enabled: true,
                                  isDark: isDark,
                                  onPressed: _controller.restock,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _ResetButton(
                              onPressed: _controller.reset, isDark: isDark),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _ActivityLog(
                        events: _controller.recentEvents, isDark: isDark),
                    const SizedBox(height: 20),
                    _FlowCard(stockCount: product.stock, isDark: isDark),
                    const SizedBox(height: 32),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Product Selector ──────────────────────────────────────────────────────────

class _ProductSelector extends StatelessWidget {
  final List<Product> products;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool isDark;

  const _ProductSelector({
    required this.products,
    required this.selectedIndex,
    required this.onSelect,
    required this.isDark,
  });

  static const _icons = [
    Icons.laptop_mac_rounded,
    Icons.phone_iphone_rounded,
    Icons.headphones_rounded,
    Icons.tablet_mac_rounded,
    Icons.watch_rounded,
    Icons.camera_alt_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: products.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final product = products[index];
          final isSelected = index == selectedIndex;
          final icon = _icons[index % _icons.length];

          return GestureDetector(
            onTap: () => onSelect(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 82,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF6C63FF)
                    : isDark
                        ? const Color(0xFF1A1A2E)
                        : Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? const Color(0xFF6C63FF).withValues(alpha: 0.35)
                        : Colors.black.withValues(alpha: 0.05),
                    blurRadius: isSelected ? 14 : 6,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      product.imageUrls.first,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, err, trace) => Icon(
                        icon,
                        size: 28,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF6C63FF),
                      ),
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Icon(
                          icon,
                          size: 28,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF6C63FF),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.name.split(' ').first,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : isDark
                              ? const Color(0xFF9CA3AF)
                              : const Color(0xFF6B7280),
                      fontSize: 10,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Stats Row ─────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final int maxStock;
  final int totalSold;
  final int totalRestocked;
  final bool isDark;

  const _StatsRow({
    required this.maxStock,
    required this.totalSold,
    required this.totalRestocked,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _StatCard(
            label: 'Stock máximo',
            value: '$maxStock',
            icon: Icons.inventory_rounded,
            color: const Color(0xFF6C63FF),
            isDark: isDark,
          ),
          const SizedBox(width: 10),
          _StatCard(
            label: 'Total vendido',
            value: '$totalSold',
            icon: Icons.shopping_bag_rounded,
            color: const Color(0xFFEF4444),
            isDark: isDark,
          ),
          const SizedBox(width: 10),
          _StatCard(
            label: 'Reabastecido',
            value: '$totalRestocked',
            icon: Icons.add_box_rounded,
            color: const Color(0xFF10B981),
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFF6B7280)
                    : const Color(0xFF9CA3AF),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Action Button ─────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final String sublabel;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final bool enabled;
  final bool isDark;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.enabled,
    required this.isDark,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          color: enabled
              ? bgColor
              : isDark
                  ? const Color(0xFF1A1A2E)
                  : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: enabled
                ? color.withValues(alpha: 0.25)
                : isDark
                    ? const Color(0xFF2D2D45)
                    : const Color(0xFFE5E7EB),
            width: 1.5,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: enabled ? color : const Color(0xFFD1D5DB), size: 22),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: enabled ? color : const Color(0xFFD1D5DB),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  sublabel,
                  style: TextStyle(
                    color: enabled
                        ? color.withValues(alpha: 0.6)
                        : const Color(0xFFE5E7EB),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reset Button ──────────────────────────────────────────────────────────────

class _ResetButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isDark;

  const _ResetButton({required this.onPressed, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A2E) : const Color(0xFFF8F9FE),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? const Color(0xFF2D2D45) : const Color(0xFFE5E7EB),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.refresh_rounded,
                color: isDark
                    ? const Color(0xFF6B7280)
                    : const Color(0xFF9CA3AF),
                size: 18),
            const SizedBox(width: 8),
            Text(
              'Reiniciar stock',
              style: TextStyle(
                color: isDark
                    ? const Color(0xFF6B7280)
                    : const Color(0xFF9CA3AF),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Activity Log ──────────────────────────────────────────────────────────────

class _ActivityLog extends StatelessWidget {
  final List<StockEvent> events;
  final bool isDark;

  const _ActivityLog({required this.events, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EFFF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.bolt_rounded,
                        color: Color(0xFF6C63FF), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Eventos del Stream',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFF0F4FF)
                          : const Color(0xFF1A1A2E),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${events.length} eventos',
                  style: const TextStyle(
                    color: Color(0xFF6C63FF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (events.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    const Icon(Icons.touch_app_rounded,
                        size: 36, color: Color(0xFFD1D5DB)),
                    const SizedBox(height: 8),
                    Text(
                      'Presiona Vender o Reabastecer\npara ver los eventos aquí',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFF6B7280)
                            : const Color(0xFF9CA3AF),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ...events.asMap().entries.map((entry) {
            final i = entry.key;
            final event = entry.value;
            final isSell = event.type == EventType.sell;
            final isReset = event.type == EventType.reset;
            final color = isReset
                ? const Color(0xFF6C63FF)
                : isSell
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF10B981);
            final isFirst = i == 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: isFirst
                    ? color.withValues(alpha: isDark ? 0.10 : 0.05)
                    : isDark
                        ? const Color(0xFF13132A)
                        : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border(left: BorderSide(color: color, width: 3)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isReset
                            ? Icons.refresh_rounded
                            : isSell
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded,
                        size: 14,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.label,
                            style: TextStyle(
                              color: isDark
                                  ? const Color(0xFFF0F4FF)
                                  : const Color(0xFF374151),
                              fontSize: 13,
                              fontWeight: isFirst
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Stock → ${event.stockAfter} unidades',
                            style: TextStyle(
                              color: isDark
                                  ? const Color(0xFF6B7280)
                                  : const Color(0xFF9CA3AF),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      event.timeFormatted,
                      style: const TextStyle(
                        color: Color(0xFFD1D5DB),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ── Flow Card ─────────────────────────────────────────────────────────────────

class _FlowCard extends StatelessWidget {
  final int stockCount;
  final bool isDark;

  const _FlowCard({required this.stockCount, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EFFF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.settings_ethernet_rounded,
                    color: Color(0xFF6C63FF), size: 18),
              ),
              const SizedBox(width: 12),
              Text(
                'Flujo del StreamController',
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFF0F4FF)
                      : const Color(0xFF1A1A2E),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._buildSteps(stockCount, isDark),
        ],
      ),
    );
  }

  List<Widget> _buildSteps(int stock, bool isDark) {
    final steps = [
      ('Botón presionado', Icons.touch_app_rounded),
      ('StockController.sell() / restock()', Icons.tune_rounded),
      ('_streamController.add(product)', Icons.stream_rounded),
      ('StreamBuilder reconstruye la UI', Icons.refresh_rounded),
      ('Stock = $stock mostrado ✓', Icons.check_circle_rounded),
    ];

    return List.generate(steps.length, (i) {
      final (label, icon) = steps[i];
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15, color: const Color(0xFF6C63FF)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFD1D5DB)
                      : const Color(0xFF374151),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (i < steps.length - 1)
              const Icon(Icons.arrow_downward_rounded,
                  size: 14, color: Color(0xFFD1D5DB)),
          ],
        ),
      );
    });
  }
}
