import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:expense_tracker/features/expenses/presentation/expenses_page.dart';
import 'package:expense_tracker/services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/features/expenses/domain/expense.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:expense_tracker/features/expenses/presentation/add_expense_form.dart';
import 'package:expense_tracker/features/profile/presentation/profile_page.dart';
import 'package:expense_tracker/services/local_storage.dart';
import 'package:expense_tracker/core/theme/neumorphic.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late final List<Widget> _tabs;

  // Draggable FAB state
  Offset _fabOffset = Offset.zero;
  final double _fabSize = 56.0;
  
  OverlayEntry? _fabOverlayEntry;

  @override
  void initState() {
    super.initState();
    _tabs = [
      DashboardTab(key: const ValueKey('dashboard')),
      const ExpensesPage(),
      const ProfilePage(),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Insert overlay FAB after first layout
    if (_fabOverlayEntry == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _insertFabOverlay());
    }
  }

  void _insertFabOverlay() async {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final height = mq.size.height;
    const double edgePad = 16.0;
    const double navReserve = 80.0;

    // Try to load saved position from local storage (Hive)
    try {
      final saved = await LocalStorageService.instance.getFabOffset();
      if (saved != null) {
        // ensure saved offset is still within current bounds
        final clamped = Offset(
          saved.dx.clamp(edgePad, width - _fabSize - edgePad),
          saved.dy.clamp(edgePad, height - _fabSize - mq.padding.bottom - navReserve + 8.0),
        );
        _fabOffset = clamped;
      } else {
        _fabOffset = Offset(width - _fabSize - edgePad, height - mq.padding.bottom - _fabSize - navReserve);
      }
    } catch (e) {
      // fallback to default position
      _fabOffset = Offset(width - _fabSize - edgePad, height - mq.padding.bottom - _fabSize - navReserve);
    }

    // overlay inserted and ready
    _fabOverlayEntry = OverlayEntry(builder: (context) {
      return Positioned(
        left: _fabOffset.dx,
        top: _fabOffset.dy,
        child: _buildOverlayFab(),
      );
    });

    Overlay.of(context).insert(_fabOverlayEntry!);
  }

  Widget _buildOverlayFab() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
  onPanStart: (_) {},
      onPanUpdate: (details) {
        final mq = MediaQuery.of(context);
        const double edgePad = 16.0;
        const double navReserve = 80.0;
        final maxW = mq.size.width;
        final maxH = mq.size.height;
        final newOffset = Offset(
          (_fabOffset.dx + details.delta.dx).clamp(edgePad, maxW - _fabSize - edgePad),
          (_fabOffset.dy + details.delta.dy).clamp(edgePad, maxH - _fabSize - mq.padding.bottom - navReserve + 8.0),
        );
        _fabOffset = newOffset;
        _fabOverlayEntry?.markNeedsBuild();
      },
      onPanEnd: (_) async {
        // snap
        final mq = MediaQuery.of(context);
        final maxW = mq.size.width;
        final centerX = _fabOffset.dx + _fabSize / 2;
        const double edgePad = 16.0;
        final targetX = (centerX < maxW / 2) ? edgePad : (maxW - _fabSize - edgePad);
        _fabOffset = Offset(targetX, _fabOffset.dy);
        _fabOverlayEntry?.markNeedsBuild();

        // Save position to local storage
        try {
          await LocalStorageService.instance.saveFabOffset(_fabOffset);
        } catch (e) {
          // ignore storage errors
          print('Warning: failed to save FAB position: $e');
        }
      },
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddExpenseForm()));
      },
      child: Container(
        width: _fabSize,
        height: _fabSize,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: NeumorphicTheme.baseColor,
          boxShadow: [
            BoxShadow(
              color: NeumorphicTheme.darkShadow,
              offset: const Offset(4, 4),
              blurRadius: 8,
              spreadRadius: -2,
            ),
            BoxShadow(
              color: NeumorphicTheme.lightShadow,
              offset: const Offset(-4, -4),
              blurRadius: 8,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Icon(
          Icons.add,
          color: NeumorphicTheme.accentColor,
          size: 30,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fabOverlayEntry?.remove();
    _fabOverlayEntry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get the bottom padding to account for the navigation bar
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        // Make the system navigation bar semi-transparent so the
        // curved navigation bar blends better with the system UI.
        systemNavigationBarColor: Theme.of(context).primaryColor.withOpacity(0.22),
        systemNavigationBarIconBrightness: Brightness.light,
        // Keep status bar transparent for an edge-to-edge look
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Container(
        color: Theme.of(context).primaryColor,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: 80 + bottomPadding),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _tabs[_currentIndex],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            margin: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
            child: CurvedNavigationBar(
              index: _currentIndex,
              height: 65.0,
              backgroundColor: Colors.transparent,
              color: Theme.of(context).primaryColor,
              buttonBackgroundColor: Theme.of(context).colorScheme.secondary,
              animationDuration: const Duration(milliseconds: 300),
              animationCurve: Curves.easeInOut,
              letIndexChange: (index) => true,
              items: const <Widget>[
                Icon(Icons.dashboard, size: 30, color: Colors.white),
                Icon(Icons.list, size: 30, color: Colors.white),
                Icon(Icons.person, size: 30, color: Colors.white),
              ],
              onTap: (i) => setState(() => _currentIndex = i),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String amount;

  const _SummaryCard({required this.title, required this.amount});

  @override
  Widget build(BuildContext context) {
    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title, 
            style: TextStyle(color: NeumorphicTheme.subtitleColor),
          ),
          const SizedBox(height: 8),
          Text(
            amount, 
            style: TextStyle(
              color: NeumorphicTheme.textColor,
              fontSize: 20, 
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// Simple monthly bar chart built with basic widgets (no external package)
class _MonthlyBarChart extends StatelessWidget {
  final Map<int, double> dayTotals; // day -> amount
  final int daysInMonth;

  const _MonthlyBarChart({required this.dayTotals, required this.daysInMonth});

  @override
  Widget build(BuildContext context) {
    final values = List<double>.generate(daysInMonth, (i) => dayTotals[i + 1] ?? 0.0);
    final maxY = (values.isEmpty) ? 1.0 : (values.reduce((a, b) => a > b ? a : b));
    final displayMax = (maxY <= 0) ? 1.0 : (maxY * 1.2);

    return SizedBox(
      height: 180,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Y axis top label
            Align(
              alignment: Alignment.topRight,
              child: Text('\$${displayMax.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12)),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(daysInMonth, (i) {
                  final day = i + 1;
                  final amt = values[i];
                  final heightFactor = (displayMax == 0) ? 0.0 : (amt / displayMax);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            fit: FlexFit.tight,
                            child: FractionallySizedBox(
                              heightFactor: heightFactor,
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: NeumorphicTheme.baseColor,
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: NeumorphicTheme.darkShadow,
                                      offset: const Offset(2, 2),
                                      blurRadius: 4,
                                      spreadRadius: -2,
                                    ),
                                    BoxShadow(
                                      color: NeumorphicTheme.lightShadow,
                                      offset: const Offset(-2, -2),
                                      blurRadius: 4,
                                      spreadRadius: -2,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          // show day labels sparingly
                          if (day == 1 || day % 5 == 0 || day == daysInMonth)
                            Text('$day', style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  Future<void> _refresh() async {
    // For now, just wait a short duration. The StreamBuilder will pick up changes.
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Color _getCategoryColor(String category) {
    // Assign colors to categories
    final categoryColors = {
      'Food': const Color(0xFFFF6B6B),
      'Transport': const Color(0xFF4ECDC4),
      'Shopping': const Color(0xFFFFE66D),
      'Entertainment': const Color(0xFFB565D8),
      'Health': const Color(0xFF95E1D3),
      'Bills': const Color(0xFFFF9A9A),
      'Other': const Color(0xFFB0B0B0),
    };
    
    return categoryColors[category] ?? NeumorphicTheme.accentColor;
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseService.instance.currentUser?.uid;
    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view dashboard')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary cards (calculate totals from Firestore)
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseService.instance.expensesCollection(userId).snapshots(),
                builder: (context, snapTotals) {
                  if (snapTotals.hasError) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Center(child: Text('Error loading totals')),
                    );
                  }

                  if (snapTotals.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final docs = snapTotals.data?.docs ?? [];
                  double total = 0.0;
                  double monthTotal = 0.0;
                  final now = DateTime.now();

                  for (final d in docs) {
                    final data = d.data();
                    try {
                      final amt = (data['amount'] as num).toDouble();
                      total += amt;
                      // date stored as Timestamp
                      final ts = data['date'];
                      DateTime dt;
                      if (ts is Timestamp) {
                        dt = ts.toDate();
                      } else if (ts is DateTime) {
                        dt = ts;
                      } else {
                        dt = DateTime.tryParse(ts.toString()) ?? now;
                      }
                      if (dt.year == now.year && dt.month == now.month) {
                        monthTotal += amt;
                      }
                    } catch (_) {
                      // ignore malformed doc
                    }
                  }

                  return Row(
                    children: [
                      Expanded(child: _SummaryCard(title: 'Total', amount: '\$${total.toStringAsFixed(2)}')),
                      const SizedBox(width: 12),
                      Expanded(child: _SummaryCard(title: 'This month', amount: '\$${monthTotal.toStringAsFixed(2)}')),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // Monthly chart (daily totals for current month)
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseService.instance.expensesCollection(userId).snapshots(),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return const Card(
                      child: SizedBox(height: 160, child: Center(child: Text('Error loading chart'))),
                    );
                  }
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Card(
                      child: SizedBox(height: 160, child: Center(child: CircularProgressIndicator())),
                    );
                  }

                  final docs = snap.data?.docs ?? [];
                  final now = DateTime.now();
                  final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
                  final Map<int, double> dayTotals = {for (var i = 1; i <= daysInMonth; i++) i: 0.0};

                  for (final d in docs) {
                    final data = d.data();
                    try {
                      final amt = (data['amount'] as num).toDouble();
                      final ts = data['date'];
                      DateTime dt;
                      if (ts is Timestamp) {
                        dt = ts.toDate();
                      } else if (ts is DateTime) {
                        dt = ts;
                      } else {
                        dt = DateTime.tryParse(ts.toString()) ?? now;
                      }
                      if (dt.year == now.year && dt.month == now.month) {
                        dayTotals[dt.day] = (dayTotals[dt.day] ?? 0.0) + amt;
                      }
                    } catch (_) {}
                  }

                  return NeumorphicCard(child: _MonthlyBarChart(dayTotals: dayTotals, daysInMonth: daysInMonth));
                },
              ),
              const SizedBox(height: 16),

              // Category breakdown
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseService.instance.expensesCollection(userId).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return NeumorphicCard(
                      child: Center(child: Text('Error loading categories')),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return NeumorphicCard(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];
                  final now = DateTime.now();
                  final Map<String, double> categoryTotals = {};
                  double monthTotal = 0.0;

                  for (final d in docs) {
                    final data = d.data();
                    try {
                      final amt = (data['amount'] as num).toDouble();
                      final category = data['category']?.toString() ?? 'Other';
                      final ts = data['date'];
                      DateTime dt;
                      if (ts is Timestamp) {
                        dt = ts.toDate();
                      } else if (ts is DateTime) {
                        dt = ts;
                      } else {
                        dt = DateTime.tryParse(ts.toString()) ?? now;
                      }
                      
                      // Only count current month
                      if (dt.year == now.year && dt.month == now.month) {
                        categoryTotals[category] = (categoryTotals[category] ?? 0.0) + amt;
                        monthTotal += amt;
                      }
                    } catch (_) {}
                  }

                  if (categoryTotals.isEmpty) {
                    return NeumorphicCard(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'No expenses this month',
                            style: TextStyle(color: NeumorphicTheme.subtitleColor),
                          ),
                        ),
                      ),
                    );
                  }

                  // Sort categories by amount (highest first)
                  final sortedCategories = categoryTotals.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value));

                  return NeumorphicCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Category Breakdown (This Month)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: NeumorphicTheme.textColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...sortedCategories.map((entry) {
                          final percentage = monthTotal > 0 ? (entry.value / monthTotal * 100) : 0.0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: _getCategoryColor(entry.key),
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          entry.key,
                                          style: TextStyle(
                                            color: NeumorphicTheme.textColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '\$${entry.value.toStringAsFixed(2)} (${percentage.toStringAsFixed(1)}%)',
                                      style: TextStyle(
                                        color: NeumorphicTheme.subtitleColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                // Progress bar
                                Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    color: NeumorphicTheme.baseColor,
                                    boxShadow: [
                                      BoxShadow(
                                        color: NeumorphicTheme.darkShadow.withOpacity(0.3),
                                        offset: const Offset(1, 1),
                                        blurRadius: 2,
                                        spreadRadius: -1,
                                      ),
                                    ],
                                  ),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: percentage / 100,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(3),
                                        gradient: LinearGradient(
                                          colors: [
                                            _getCategoryColor(entry.key),
                                            _getCategoryColor(entry.key).withOpacity(0.7),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              const Text('Recent transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseService.instance
                    .expensesCollection(userId)
                    .orderBy('date', descending: true)
                    .limit(10)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(child: Text('No recent transactions')),
                    );
                  }

                  final expenses = docs.map((d) {
                    final data = d.data();
                    final mapWithId = {...data, 'id': d.id};
                    return Expense.fromMap(mapWithId);
                  }).toList();

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: expenses.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final e = expenses[index];
                      return ListTile(
                        title: Text(e.title),
                        subtitle: Text(e.category),
                        trailing: Text('\$${e.amount.toStringAsFixed(2)}'),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
